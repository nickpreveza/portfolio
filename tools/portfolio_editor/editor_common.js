'use strict';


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
