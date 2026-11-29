'use strict';

const labels = {game: 'Game', jam: 'Game jam', art: 'Art', side: 'Side project', workshop: 'Workshop'};
const byId = (id) => document.getElementById(id);
const form = byId('form');
const fields = form.elements;
const textFields = ['title', 'slug', 'category', 'role', 'year', 'badge', 'summary', 'link', 'linkLabel', 'presentationUrl'];
const megabyte = 1024 * 1024;
const maxSourceBytes = 40 * megabyte;
const saveSizeMessage = 'These images are too large to save together. Save the project with fewer images, then add the rest in another save.';
const uploads = new Map();
let entries = [];
let revision;
let token;
let canImportImages;
let maxSaveBytes = 48 * megabyte;
let maxImageBytes = 12 * megabyte;
let original = null;
let mode = 'card';
let dirty = false;
let saving = false;

function element(tag, text, className) {
  const node = document.createElement(tag);
  if (text != null) node.textContent = text;
  if (className) node.className = className;
  return node;
}

function button(label, action) {
  const node = element('button', label);
  node.type = 'button';
  node.addEventListener('click', action);
  return node;
}

function message(text, error = false) {
  const status = byId('message');
  status.textContent = text;
  status.dataset.error = String(error);
}

function makeSlug(text) {
  return text.normalize('NFKD').toLowerCase().replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9]+/g, '-').slice(0, 72).replace(/^-|-$/g, '');
}

function sortKey(project) {
  return project.sortDate || (/^\d{4}$/.test(project.year) ? Number(project.year) * 100 : 0);
}

function renderCatalog() {
  const search = byId('filter').value.trim().toLowerCase();
  const projects = entries.filter((item) => [item.title, ...item.tags].some(
    (text) => text.toLowerCase().includes(search),
  )).sort((left, right) => sortKey(right) - sortKey(left));
  byId('projects').replaceChildren(...projects.map((project) => {
    const item = button('', () => openDraft(project));
    item.append(element('span', project.title), element('small',
      [labels[project.category], project.year].filter(Boolean).join(' · ')));
    item.setAttribute('aria-current', String(original?.slug === project.slug));
    return item;
  }));
}

function assignUpload(slot, file) {
  const previous = uploads.get(slot);
  if (previous) URL.revokeObjectURL(previous.url);
  if (file) uploads.set(slot, {file, url: URL.createObjectURL(file)});
  else uploads.delete(slot);
}

function imageSlot(label, current = '') {
  const slot = element('div', null, 'image-slot');
  slot.dataset.path = current;
  const thumbnail = element('img');
  thumbnail.alt = label + ' preview';
  const picker = element('input');
  picker.type = 'file';
  picker.accept = 'image/png,image/jpeg,image/webp,image/gif';
  picker.disabled = !canImportImages;
  const control = element('label', label);
  control.append(picker);
  const clear = button('Remove ' + label.toLowerCase(), () => {
    assignUpload(slot, null);
    slot.dataset.path = '';
    picker.value = '';
    refresh();
    changed();
  });

  function refresh() {
    const url = imageUrl(slot);
    thumbnail.hidden = !url;
    clear.hidden = !url;
    if (url) thumbnail.src = url;
    else thumbnail.removeAttribute('src');
  }

  picker.addEventListener('change', () => {
    const file = picker.files?.[0];
    if (!file) return;
    if (file.size > maxSourceBytes) {
      picker.value = '';
      message('Choose a source image no larger than 40 MB.', true);
      return;
    }
    assignUpload(slot, file);
    picker.value = '';
    refresh();
    changed();
  });
  slot.append(control, thumbnail, clear);
  refresh();
  return slot;
}

function imageUrl(slot) {
  return uploads.get(slot)?.url || (slot.dataset.path ? '/' + slot.dataset.path : '');
}

function rowField(label, value, multiline = false) {
  const container = element('label', label);
  const input = element(multiline ? 'textarea' : 'input');
  input.required = true;
  if (multiline) input.rows = 4;
  input.value = value;
  container.append(input);
  return container;
}

function rowActions(row, slot) {
  const actions = element('div', null, 'row-actions');
  actions.append(
    button('Move up', () => {
      if (row.previousElementSibling) row.parentNode.insertBefore(row, row.previousElementSibling);
      changed();
    }),
    button('Move down', () => {
      if (row.nextElementSibling) row.parentNode.insertBefore(row.nextElementSibling, row);
      changed();
    }),
    button('Remove', () => {
      if (slot) assignUpload(slot, null);
      row.remove();
      changed();
    }),
  );
  return actions;
}

function appendRow(type, value) {
  const row = element('div', null, 'row');
  if (type === 'gallery') {
    const slot = imageSlot('Gallery image', value.file ? 'assets/media/' + value.file + '.webp' : '');
    row.dataset.file = value.file || '';
    row.dataset.video = String(Boolean(value.hasVideo));
    row.append(slot, rowField('Caption', value.caption));
    if (value.hasVideo) row.append(element('small', 'Has a video clip. Replacing the image makes this a still.'));
    row.append(rowActions(row, slot));
  } else {
    const section = type === 'sections';
    row.append(
      rowField(section ? 'Heading' : 'Label', value[0]),
      rowField(section ? 'Text' : 'URL', value[1], section),
      rowActions(row),
    );
  }
  byId(type).append(row);
  return row;
}

function openDraft(project, force = false) {
  if (saving && !force) return;
  if (!force && dirty && !window.confirm('Discard the unsaved changes to this project?')) return;
  for (const slot of uploads.keys()) assignUpload(slot, null);
  original = project;
  const data = project || {category: 'game'};
  form.hidden = false;
  for (const name of textFields) fields[name].value = data[name] || '';
  fields.slug.readOnly = Boolean(project);
  delete fields.slug.dataset.manual;
  const sortDate = data.sortDate ? String(data.sortDate) : '';
  fields.sortDate.value = sortDate.endsWith('00') ? sortDate.slice(0, 4)
    : sortDate ? sortDate.slice(0, 4) + '-' + sortDate.slice(4) : '';
  fields.tags.value = data.tags?.join(', ') || '';
  const avatar = imageSlot('Profile picture', data.avatar);
  const cover = imageSlot('Cover image', data.cover);
  avatar.id = 'avatar';
  cover.id = 'cover';
  byId('images').replaceChildren(avatar, cover);
  for (const type of ['gallery', 'sections', 'supportingLinks']) {
    byId(type).replaceChildren();
    const rows = type === 'gallery' ? data[type] || [] : Object.entries(data[type] || {});
    for (const row of rows) appendRow(type, row);
  }
  dirty = false;
  renderCatalog();
  renderPreview();
  message('');
}

function readRows(type, strict) {
  const pairs = Array.from(byId(type).children, (row) => Array.from(
    row.querySelectorAll('input, textarea'), (input) => input.value.trim(),
  ));
  if (strict && new Set(pairs.map(([label]) => label)).size !== pairs.length) {
    throw new Error('Use a unique label for each ' + (type === 'sections' ? 'section.' : 'supporting link.'));
  }
  return Object.fromEntries(pairs.filter(([label, value]) => label && value));
}

function draft(strict = false) {
  const entry = structuredClone(original || {});
  for (const name of textFields) {
    const value = fields[name].value.trim();
    if (['badge', 'link', 'linkLabel', 'presentationUrl'].includes(name) && !value) delete entry[name];
    else entry[name] = value;
  }
  const sortDate = fields.sortDate.value.trim();
  if (sortDate) {
    const [year, month] = sortDate.split('-');
    if (strict && month && !(Number(month) >= 1 && Number(month) <= 12)) {
      throw new Error('Enter a month between 01 and 12, or use just the year.');
    }
    entry.sortDate = Number(year) * 100 + Number(month || 0);
  } else delete entry.sortDate;
  entry.tags = [...new Set(fields.tags.value.split(',').map((tag) => tag.trim()).filter(Boolean))];
  for (const field of ['avatar', 'cover']) {
    const path = byId(field).dataset.path;
    if (path) entry[field] = path;
    else delete entry[field];
  }
  entry.sections = readRows('sections', strict);
  entry.supportingLinks = readRows('supportingLinks', strict);
  return entry;
}

function previewImage(url, alt, className) {
  const node = element('img', null, className);
  node.src = url;
  node.alt = alt;
  return node;
}

function renderPreview() {
  if (form.hidden) return;
  const entry = draft();
  const title = entry.title || 'Untitled project';
  byId('form-title').textContent = title;
  byId('route').textContent = entry.slug ? '#/project/' + entry.slug : 'Enter a title to set the project URL';
  const page = mode === 'page';
  const mock = element('article', null, page ? 'mock mock-page' : 'mock');
  const body = element('div', null, 'mock-body');
  const coverUrl = imageUrl(byId('cover'));
  const avatarUrl = imageUrl(byId('avatar'));
  const cover = coverUrl ? previewImage(coverUrl, 'Cover', 'mock-cover') : element('div', null, 'mock-cover');
  if (!page) mock.append(cover);
  const titleRow = element('div', null, 'mock-title');
  if (avatarUrl) titleRow.append(previewImage(avatarUrl, '', 'mock-avatar'));
  titleRow.append(element('h4', title));
  body.append(titleRow);
  const pills = element('div', null, 'pills');
  for (const label of [labels[entry.category], entry.year, entry.badge, ...entry.tags].filter(Boolean)) {
    pills.append(element('span', label, 'pill'));
  }
  body.append(pills);
  if (page && entry.role) body.append(element('strong', entry.role));
  if (entry.summary) body.append(element('p', entry.summary));

  if (page) {
    for (const label of [...(entry.link ? [entry.linkLabel || 'Open the project'] : []),
      ...Object.keys(entry.supportingLinks), ...(entry.presentationUrl ? ['Open in Canva'] : [])]) {
      body.append(element('strong', label));
    }
    if (coverUrl) body.append(cover);
    const gallery = element('div', null, 'mock-gallery');
    for (const row of byId('gallery').children) {
      const url = imageUrl(row.querySelector('.image-slot'));
      if (!url) continue;
      const caption = row.querySelector('label:nth-child(2) input').value;
      const figure = element('figure');
      figure.append(previewImage(url, '', ''), element('figcaption', caption));
      gallery.append(figure);
    }
    if (gallery.children.length) body.append(gallery);
    for (const [heading, value] of Object.entries(entry.sections)) {
      body.append(element('h4', heading), element('p', value));
    }
  }
  mock.append(body);
  byId('preview').replaceChildren(mock);
}

function changed() {
  dirty = true;
  renderPreview();
}

function encode(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.addEventListener('load', () => resolve(reader.result.split(',')[1]));
    reader.addEventListener('error', () => reject(new Error('An image could not be read.')));
    reader.readAsDataURL(file);
  });
}

async function optimizeImage(file, limit) {
  let bitmap;
  try {
    bitmap = await createImageBitmap(file);
  } catch {
    throw new Error(`Could not open “${file.name}”. Choose a PNG, JPEG, WebP or GIF.`);
  }

  try {
    if (bitmap.width * bitmap.height > 40_000_000) {
      throw new Error(`“${file.name}” exceeds 40 megapixels. Resize it before adding it to the draft.`);
    }
    const scale = Math.min(1, limit / Math.max(bitmap.width, bitmap.height));
    if (scale === 1 && file.type === 'image/webp' && file.size <= 256 * 1024) return file;

    const canvas = document.createElement('canvas');
    canvas.width = Math.max(1, Math.round(bitmap.width * scale));
    canvas.height = Math.max(1, Math.round(bitmap.height * scale));
    try {
      canvas.getContext('2d').drawImage(bitmap, 0, 0, canvas.width, canvas.height);
      const webp = await new Promise((resolve) => canvas.toBlob(resolve, 'image/webp', 0.85));
      if (webp?.type !== 'image/webp') {
        throw new Error('This browser could not create a WebP image. Try Chrome or Edge.');
      }
      return scale === 1 && file.type === 'image/webp' && file.size < webp.size ? file : webp;
    } finally {
      canvas.width = canvas.height = 0;
    }
  } finally {
    bitmap.close();
  }
}

async function save(event) {
  event.preventDefault();
  if (saving) return;
  saving = true;
  byId('save').disabled = true;
  byId('new').disabled = true;
  form.inert = true;
  message(uploads.size ? 'Optimizing images…' : 'Saving project…');
  try {
    const entry = draft(true);
    let encodedImageBytes = 0;
    async function encodeUpload(upload, limit) {
      upload.optimized ??= await optimizeImage(upload.file, limit);
      if (upload.optimized.size > maxImageBytes) {
        throw new Error(`“${upload.file.name}” is still too large after compression.`);
      }
      encodedImageBytes += 4 * Math.ceil(upload.optimized.size / 3);
      if (encodedImageBytes >= maxSaveBytes) throw new Error(saveSizeMessage);
      return encode(upload.optimized);
    }

    const assets = {};
    for (const field of ['avatar', 'cover']) {
      const upload = uploads.get(byId(field));
      if (upload) assets[field] = await encodeUpload(upload, field === 'avatar' ? 480 : 1600);
    }
    entry.gallery = [];
    for (const row of byId('gallery').children) {
      const slot = row.querySelector('.image-slot');
      const upload = uploads.get(slot);
      if (!upload && !slot.dataset.path) throw new Error('Choose an image for every gallery entry or remove the empty row.');
      const caption = row.querySelector('label:nth-child(2) input').value;
      entry.gallery.push(upload ? {caption, upload: await encodeUpload(upload, 1600)}
        : {caption, file: row.dataset.file, ...(row.dataset.video === 'true' ? {hasVideo: true} : {})});
    }
    const requestBody = JSON.stringify({entry, uploads: assets, originalSlug: original?.slug ?? null, revision});
    if (new Blob([requestBody]).size > maxSaveBytes) throw new Error(saveSizeMessage);
    message('Saving project…');

    let response;
    try {
      response = await fetch('/api/save', {
        method: 'POST',
        headers: {'Content-Type': 'application/json', 'X-Editor-Token': token},
        body: requestBody,
      });
    } catch {
      throw new Error('The browser lost contact with the local editor before it could confirm the save. Your draft is still open. Check that the editor terminal is running, then try again.');
    }
    if (response.status === 413) throw new Error(saveSizeMessage);
    const result = await response.json();
    if (!response.ok) throw new Error(result.error || 'The project could not be saved.');
    revision = result.revision;
    const index = entries.findIndex((project) => project.slug === result.entry.slug);
    if (index < 0) entries.push(result.entry);
    else entries[index] = result.entry;
    openDraft(result.entry, true);
    message('Saved to the portfolio files.');
  } catch (error) {
    message(error.message, true);
  } finally {
    saving = false;
    byId('save').disabled = false;
    byId('new').disabled = false;
    form.inert = false;
  }
}

for (const [value, label] of Object.entries(labels)) {
  const option = element('option', label);
  option.value = value;
  fields.category.append(option);
}
byId('filter').addEventListener('input', renderCatalog);
byId('new').addEventListener('click', () => openDraft(null));
form.addEventListener('submit', save);
form.addEventListener('input', (event) => {
  if (event.target === fields.title && !original && !fields.slug.dataset.manual) {
    fields.slug.value = makeSlug(fields.title.value);
  }
  if (event.target === fields.slug) fields.slug.dataset.manual = 'true';
  if (event.target.type !== 'file') changed();
});
for (const trigger of form.querySelectorAll('[data-add]')) {
  trigger.addEventListener('click', () => {
    const type = trigger.dataset.add;
    const row = appendRow(type, type === 'gallery' ? {caption: ''} : ['', '']);
    row.querySelector('input:not(:disabled)')?.focus();
    changed();
  });
}
for (const trigger of form.querySelectorAll('[data-view]')) {
  trigger.addEventListener('click', () => {
    mode = trigger.dataset.view;
    for (const view of form.querySelectorAll('[data-view]')) {
      view.setAttribute('aria-pressed', String(view === trigger));
    }
    renderPreview();
  });
}
window.addEventListener('beforeunload', (event) => {
  if (!dirty) return;
  event.preventDefault();
  event.returnValue = '';
});

async function start() {
  try {
    const response = await fetch('/api/catalog');
    if (!response.ok) throw new Error('The catalog could not be loaded.');
    const data = await response.json();
    ({entries, revision, token, canImportImages} = data);
    maxSaveBytes = data.maxSaveBytes ?? maxSaveBytes;
    maxImageBytes = data.maxImageBytes ?? maxImageBytes;
    if (!canImportImages) byId('image-help').textContent = 'Install FFmpeg to import images. Text and existing media can still be edited.';
    byId('new').disabled = false;
    form.querySelector('.form-header').append(byId('message'));
    openDraft([...entries].sort((left, right) => sortKey(right) - sortKey(left))[0] || null);
    for (const trigger of form.querySelectorAll('[data-add="gallery"]')) trigger.disabled = !canImportImages;
  } catch (error) {
    message(error.message, true);
  }
}

start();
