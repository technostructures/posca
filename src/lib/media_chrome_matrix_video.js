import { SuperVideoElement } from 'super-media-element';

class MatrixVideo extends SuperVideoElement {

  async load() {
    // we start rendering nativeEl and add a tick so it exists
    this.loadComplete?.resolve();
    await this.loadComplete;
    await Promise.resolve();

    if (!this.src.startsWith('blob:')) {
      await window.fetch(this.src)
        .then((response) => {
          if (!response.ok) {
            throw new Error(`HTTP error! Status: ${response.status}`);
          }

          return response.blob();
        })
        .then((response) => {
          this.nativeEl.src = URL.createObjectURL(response);
        });
    }
  }
}

if (!globalThis.customElements.get('matrix-video')) {
  globalThis.customElements.define('matrix-video', MatrixVideo);
}

export default MatrixVideo;
