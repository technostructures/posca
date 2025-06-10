import { Image } from "@tiptap/extension-image";

export default Image.extend({
  addNodeView() {
    return ({
      HTMLAttributes
    }) => {
      HTMLAttributes.src = window.matrixc.mxcUrlToHttp(HTMLAttributes.src, 100, 100, "scale", true)

      const imageItem = document.createElement('img')

      Object.entries(this.options.HTMLAttributes).forEach(([key, value]) => {
        imageItem.setAttribute(key, value)
      })

      Object.entries(HTMLAttributes).forEach(([key, value]) => {
        imageItem.setAttribute(key, value)
      })

      return {
        dom: imageItem
      }
    }
  },
})
