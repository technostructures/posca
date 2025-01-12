import DOMPurify from 'dompurify';

DOMPurify.addHook('uponSanitizeElement', function(node, data) {
  if (data.tagName === 'img') {
    if (!node.getAttribute('src').startsWith('mxc://')) {
      return node.parentNode && node.parentNode.removeChild(node)
    } else {
      node.setAttribute('src', window.matrixc.mxcUrlToHttp(node.getAttribute('src'), 400, 400, "scale", true))
    }
  }
})

export default function sanitize(s) {
  return DOMPurify.sanitize(s)
}
