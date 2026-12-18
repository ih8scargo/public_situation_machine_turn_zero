// Only the browser holds either handle. The existing Groundward read supplies the authorized File.
export class GroundwardLocalFile {
  constructor(browser, publish) {
    this.browser = browser
    this.publish = publish
  }

  show(reading) {
    const exact = reading?.local_file
    const previous = this.exact
    if (!exact || previous?.folder !== exact.folder ||
        previous?.id !== exact.id || previous?.revision !== exact.revision) this.directory = null

    this.exact = exact
    this.request = null
    const supported = typeof this.browser.showDirectoryPicker === "function" &&
      typeof this.browser.showOpenFilePicker === "function"
    this.update(exact && !supported ? "This browser does not offer a local folder chooser." : "")
  }

  update(status) {
    this.publish({status, bound: Boolean(this.directory), available: Boolean(this.exact),
      supported: typeof this.browser.showDirectoryPicker === "function" &&
        typeof this.browser.showOpenFilePicker === "function", busy: Boolean(this.request)})
  }

  async choose() {
    if (!this.exact || this.request) return
    const request = this.request = {}
    this.update("")
    try {
      const directory = await this.browser.showDirectoryPicker({mode:"read"})
      if (this.request !== request) return
      this.directory = directory
      this.request = null
      this.update("Local folder elected for this Groundward File.")
    } catch (error) {
      if (this.request !== request) return
      this.request = this.directory = null
      this.update(error.name === "AbortError" ? "Folder choice closed." : "Local folder access refused.")
    }
  }

  async check() {
    if (!this.exact || !this.directory || this.request) return
    const request = this.request = {}
    const directory = this.directory
    const exact = this.exact
    this.update("")
    try {
      const [handle] = await this.browser.showOpenFilePicker({startIn:directory, multiple:false})
      if (this.request !== request) return
      const member = await directory.resolve(handle)
      if (this.request !== request) return
      if (member?.length !== 1 || member[0] !== exact.name) {
        this.request = null
        this.update("The selected file is not the registered member of the elected local folder.")
        return
      }
      if (await directory.queryPermission({mode:"read"}) !== "granted") {
        if (this.request !== request) return
        this.request = this.directory = null
        this.update("Local folder permission is unavailable. Elect the folder again.")
        return
      }
      if (this.request !== request) return
      const file = await handle.getFile()
      if (this.request !== request) return
      if (file.size > 2 * 1024 * 1024) {
        this.request = null
        this.update("The selected file exceeds the local comparison size limit.")
        return
      }
      const digest = await this.browser.crypto.subtle.digest("SHA-256", await file.arrayBuffer())
      if (this.request !== request) return
      const current = Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2,"0")).join("")
      this.request = null
      this.update(`sha256:${current}` === exact.revision ?
        "Local file matches the exact Groundward revision." :
        "Local file revision differs from the current Groundward File.")
    } catch (error) {
      if (this.request !== request) return
      this.request = null
      const canceled = error.name === "AbortError"
      if (!canceled) this.directory = null
      this.update(canceled ? "File choice closed." : "Local file access is unavailable.")
    }
  }

  clear() {
    this.request = this.directory = null
    this.update("Local folder forgotten.")
  }
}
