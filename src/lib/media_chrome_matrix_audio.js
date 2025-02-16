import { CustomAudioElement } from 'custom-media-element';

class MatrixAudio extends CustomAudioElement {
  static getTemplateHTML = (attrs) => {
    const { src, ...rest } = attrs;
    return super.getTemplateHTML(rest);
  };

  attributeChangedCallback(attrName, oldValue, newValue) {
    if (attrName !== 'src') {
      super.attributeChangedCallback(attrName, oldValue, newValue);
    }

    if (attrName === 'src' && oldValue != newValue) {
      this.load(oldValue, newValue);
    }
  }

  async load(oldSrc, newSrc) {
    URL.revokeObjectURL(oldSrc);

    if (!newSrc.startsWith('blob:')) {
      await window.fetch(newSrc)
        .then((response) => {
          if (!response.ok) {
            throw new Error(`HTTP error! Status: ${response.status}`);
          }

          return response.blob();
        })
        .then((response) => {
          const object_url = URL.createObjectURL(response);

          this.setAttribute('src', object_url);
          this.nativeEl.setAttribute('src', object_url);
        });
    }
  }
}

if (!globalThis.customElements.get('matrix-audio')) {
  globalThis.customElements.define('matrix-audio', MatrixAudio);
}

export default MatrixAudio;
