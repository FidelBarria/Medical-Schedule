import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    id: String
  }

  connect() {
    if (!this.hasIdValue) return

    const modalElement = document.getElementById(this.idValue)
    if (!modalElement || !window.bootstrap) return

    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }
}
