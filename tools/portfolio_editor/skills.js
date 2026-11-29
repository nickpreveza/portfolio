'use strict';

const form = document.getElementById('skills-form');
const groupsNav = document.getElementById('groups');
const newGroup = document.getElementById('new-group');
const saveButton = document.getElementById('save-skills');
const status = document.getElementById('message');
const uploads = new Map();
const expanded = new Set();
let groups = [];
let selected;
let projects = [];
let icons = [];
let revision;
let token;
let canImportImages;
let maxSaveBytes;
let maxImageBytes;
let dirty = false;
let saving = false;

function message(text, error = false) {
  status.textContent = text;
  status.dataset.error = String(error);
}

function markDirty() {
  if (!dirty) message('Unsaved changes');
  dirty = true;
  saveButton.disabled = false;
}

function field(label, value, update, multiline = false) {
  const wrapper = element('label', label);
  const input = element(multiline ? 'textarea' : 'input');
  input.value = value;
  if (multiline) input.rows = 4;
  input.addEventListener('input', () => {
    update(input.value);
    markDirty();
  });
  wrapper.append(input);
  return wrapper;
}

function option(value, label) {
  const item = element('option', label);
  item.value = value;
  return item;
}

function dropUpload(record) {
  const upload = uploads.get(record);
  if (upload) URL.revokeObjectURL(upload.url);
  uploads.delete(record);
}

function iconUrl(record) {
  return uploads.get(record)?.url || (record.image ? '/assets/skills/' + record.image : '');
}

function paintIcon(img, record) {
  const url = iconUrl(record);
  img.hidden = !url;
  if (url) img.src = url;
  else img.removeAttribute('src');
}

function iconField(record, titleIcon) {
  const wrapper = element('div', null, 'skill-icon-field');
  const preview = element('img');
  preview.alt = '';
  const selectLabel = element('label', 'Icon');
  const select = element('select');
  select.setAttribute('aria-label', 'Icon');
  const pending = option('', 'New upload');
  pending.disabled = true;
  select.append(option('', 'Default icon'), ...icons.map((name) => option(name, name)));
  if (uploads.has(record)) select.append(pending);
  function refresh() {
    if (uploads.has(record)) select.selectedIndex = select.options.length - 1;
    else select.value = record.image;
    paintIcon(preview, record);
    wrapper.classList.toggle('has-icon', !preview.hidden);
    if (titleIcon) paintIcon(titleIcon, record);
  }
  select.addEventListener('change', () => {
    record.image = select.value;
    dropUpload(record);
    pending.remove();
    refresh();
    markDirty();
  });
  selectLabel.append(select);
  const fileLabel = element('label', 'Upload icon');
  const input = element('input');
  input.type = 'file';
  input.accept = 'image/png,image/jpeg,image/webp,image/gif';
  input.disabled = !canImportImages;
  input.addEventListener('change', () => {
    const file = input.files?.[0];
    input.value = '';
    if (!file) return;
    if (file.size > 40 * 1024 * 1024) {
      message('Choose a source icon no larger than 40 MB.', true);
      return;
    }
    dropUpload(record);
    uploads.set(record, {file, url: URL.createObjectURL(file)});
    select.append(pending);
    refresh();
    markDirty();
  });
  fileLabel.append(input);
  wrapper.append(preview, selectLabel, fileLabel);
  refresh();
  return wrapper;
}

function moveButtons(items, record) {
  return [-1, 1].map((direction) => {
    const index = items.indexOf(record);
    const control = button(direction < 0 ? 'Move up' : 'Move down', () => {
      const target = index + direction;
      [items[index], items[target]] = [items[target], items[index]];
      markDirty();
      render();
    });
    control.disabled = index + direction < 0 || index + direction >= items.length;
    return control;
  });
}

function projectPicker(skill) {
  const section = element('section', null, 'skill-subsection');
  section.append(element('h4', 'Linked projects'));
  const select = element('select');
  select.setAttribute('aria-label', 'Add a project link');
  select.append(option('', 'Choose a project…'));
  const list = element('div', null, 'pills');
  for (const slug of skill.projects) {
    const title = projects.find((project) => project.slug === slug)?.title || slug;
    const remove = button(title + ' ×', () => {
      skill.projects = skill.projects.filter((value) => value !== slug);
      markDirty();
      render();
    });
    remove.setAttribute('aria-label', 'Remove project link ' + title);
    list.append(remove);
  }
  for (const project of projects) {
    const item = option(project.slug, project.title);
    item.disabled = skill.projects.includes(project.slug);
    select.append(item);
  }
  select.addEventListener('change', () => {
    if (!select.value) return;
    skill.projects.push(select.value);
    markDirty();
    render();
  });
  section.append(select, list);
  return section;
}

function relatedTools(skill) {
  const section = element('section', null, 'skill-subsection');
  const heading = element('div', null, 'section-heading');
  heading.append(element('h4', 'Also Experienced With'), button('+ Tool', () => {
    skill.alsoExperiencedWith.push({label: '', image: ''});
    markDirty();
    render();
  }));
  section.append(heading);
  for (const tool of skill.alsoExperiencedWith) {
    const row = element('div', null, 'row');
    const actions = element('div', null, 'row-actions');
    actions.append(...moveButtons(skill.alsoExperiencedWith, tool), button('Remove tool', () => {
      dropUpload(tool);
      skill.alsoExperiencedWith.splice(skill.alsoExperiencedWith.indexOf(tool), 1);
      markDirty();
      render();
    }));
    row.append(field('Tool name', tool.label, (value) => { tool.label = value; }), iconField(tool), actions);
    section.append(row);
  }
  return section;
}

function removeSkill(skill) {
  dropUpload(skill);
  for (const tool of skill.alsoExperiencedWith) dropUpload(tool);
  expanded.delete(skill);
}

function skillEditor(group, skill) {
  const details = element('details', null, 'skill-editor');
  details.open = expanded.has(skill);
  details.addEventListener('toggle', () => {
    if (details.open) expanded.add(skill);
    else expanded.delete(skill);
  });
  const label = element('span', skill.label || 'Untitled skill');
  const summary = element('summary');
  const icon = element('img');
  icon.alt = '';
  paintIcon(icon, skill);
  summary.append(icon, label);
  const content = element('div', null, 'skill-content');
  const actions = element('div', null, 'row-actions');
  actions.append(...moveButtons(group.skills, skill), button('Remove skill', () => {
    if (!confirm('Remove this skill from the draft?')) return;
    removeSkill(skill);
    group.skills.splice(group.skills.indexOf(skill), 1);
    markDirty();
    render();
  }));
  if (groups.length > 1) {
    const move = element('select');
    move.setAttribute('aria-label', 'Move skill to group');
    move.append(option('', 'Move to group…'));
    groups.forEach((destination, index) => {
      if (destination !== group) move.append(option(index, destination.title || 'Untitled group'));
    });
    move.addEventListener('change', () => {
      if (!move.value) return;
      const destination = groups[Number(move.value)];
      group.skills.splice(group.skills.indexOf(skill), 1);
      destination.skills.push(skill);
      selected = destination;
      markDirty();
      render();
    });
    actions.append(move);
  }
  content.append(
    field('Skill name', skill.label, (value) => {
      skill.label = value;
      label.textContent = value || 'Untitled skill';
    }),
    field('Description', skill.detail, (value) => { skill.detail = value; }, true),
    iconField(skill, icon), projectPicker(skill), relatedTools(skill), actions,
  );
  details.append(summary, content);
  return details;
}

function renderGroups() {
  groupsNav.replaceChildren(...groups.map((group) => {
    const entry = button('', () => {
      selected = group;
      render();
      groupsNav.querySelector('[aria-current="true"]')?.focus();
    });
    entry.append(
      element('span', group.title || 'Untitled group'),
      element('small', group.skills.length + (group.skills.length === 1 ? ' skill' : ' skills')),
    );
    entry.setAttribute('aria-current', String(group === selected));
    return entry;
  }));
}

function render() {
  renderGroups();
  form.replaceChildren();
  if (!selected) {
    form.append(element('p', 'Add a group to start editing skills.', 'panel'));
    return;
  }
  const group = selected;
  const header = element('section', null, 'panel');
  const actions = element('div', null, 'row-actions');
  actions.append(...moveButtons(groups, group), button('Remove group', () => {
    if (!confirm('Remove this group and its skills from the draft?')) return;
    group.skills.forEach(removeSkill);
    const index = groups.indexOf(group);
    groups.splice(index, 1);
    selected = groups[Math.min(index, groups.length - 1)];
    markDirty();
    render();
  }));
  header.append(field('Group name', group.title, (value) => {
    group.title = value;
    renderGroups();
  }), actions);
  const skills = element('section', null, 'panel');
  const heading = element('div', null, 'section-heading');
  heading.append(element('h3', 'Skills in this group'), button('+ Skill', () => {
    const skill = {label: '', image: '', detail: '', projects: [], alsoExperiencedWith: []};
    group.skills.push(skill);
    expanded.add(skill);
    markDirty();
    render();
    form.querySelector('details:last-child input')?.focus();
  }));
  skills.append(heading);
  for (const skill of group.skills) skills.append(skillEditor(group, skill));
  form.append(header, skills);
}

async function save(event) {
  event.preventDefault();
  if (saving || !dirty) return;
  saving = true;
  saveButton.disabled = newGroup.disabled = true;
  form.inert = groupsNav.inert = true;
  const selectedIndex = groups.indexOf(selected);
  const openIndices = selected?.skills.map((skill, index) => expanded.has(skill) ? index : -1) || [];
  message(uploads.size ? 'Optimizing icons…' : 'Saving skills…');
  try {
    const request = structuredClone(groups);
    let imageBytes = 0;
    async function attachIcon(record, target) {
      const upload = uploads.get(record);
      if (!upload) return;
      upload.optimized ??= await optimizeImage(upload.file, 128);
      if (upload.optimized.size > maxImageBytes) throw new Error('An icon is too large after compression.');
      imageBytes += 4 * Math.ceil(upload.optimized.size / 3);
      if (imageBytes >= maxSaveBytes) throw new Error('Save fewer new icons at a time.');
      target.imageUpload = await encode(upload.optimized);
    }
    for (const [g, group] of groups.entries()) {
      for (const [s, skill] of group.skills.entries()) {
        const target = request[g].skills[s];
        await attachIcon(skill, target);
        for (const [t, tool] of skill.alsoExperiencedWith.entries()) {
          await attachIcon(tool, target.alsoExperiencedWith[t]);
        }
      }
    }
    const body = JSON.stringify({groups: request, revision});
    if (new Blob([body]).size > maxSaveBytes) throw new Error('Save fewer new icons at a time.');
    message('Saving skills…');
    let response;
    try {
      response = await fetch('/api/skills', {
        method: 'POST',
        headers: {'Content-Type': 'application/json', 'X-Editor-Token': token},
        body,
      });
    } catch {
      throw new Error('Lost contact with the local editor. Your changes are still open. Check the editor terminal and try again.');
    }
    const result = await response.json();
    if (!response.ok) throw new Error(result.error || 'Skills could not be saved.');
    for (const record of uploads.keys()) dropUpload(record);
    ({groups, revision, icons} = result);
    selected = groups[selectedIndex];
    expanded.clear();
    for (const index of openIndices) {
      if (index >= 0 && selected?.skills[index]) expanded.add(selected.skills[index]);
    }
    dirty = false;
    render();
    message('Saved skills to the portfolio files.');
  } catch (error) {
    message(error.message, true);
  } finally {
    saving = false;
    saveButton.disabled = !dirty;
    newGroup.disabled = false;
    form.inert = groupsNav.inert = false;
  }
}

newGroup.addEventListener('click', () => {
  selected = {title: '', skills: []};
  groups.push(selected);
  markDirty();
  render();
  form.querySelector('input')?.focus();
});
form.addEventListener('submit', save);
window.addEventListener('beforeunload', (event) => {
  if (!dirty) return;
  event.preventDefault();
  event.returnValue = '';
});

async function start() {
  try {
    const response = await fetch('/api/skills');
    if (!response.ok) throw new Error('Could not load skills. Restart the local editor and try again.');
    ({groups, projects, icons, revision, token, canImportImages, maxImageBytes, maxSaveBytes} = await response.json());
    projects.sort((left, right) => left.title.localeCompare(right.title));
    selected = groups[0];
    if (selected?.skills[0]) expanded.add(selected.skills[0]);
    form.hidden = false;
    newGroup.disabled = false;
    render();
    message(canImportImages ? '' : 'Install FFmpeg to import icons. Existing icons are available.');
  } catch (error) {
    message(error.message, true);
  }
}

start();
