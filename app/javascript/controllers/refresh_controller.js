import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.interval = setInterval(() => {
      window.location.reload()
    }, 30000) // 30 segundos
  }

  disconnect() {
    clearInterval(this.interval)
  }
}