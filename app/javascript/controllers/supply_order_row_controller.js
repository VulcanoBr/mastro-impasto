import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "input"]

  highlight(event) {
    const input = event.target
    const row = input.closest('tr')
    const quantity = parseInt(input.value)

    if (quantity > 0) {
      row.classList.add("table-primary") // Cor de destaque do Bootstrap
      row.style.transition = "background-color 0.3s"
    } else {
      row.classList.remove("table-primary")
    }
  }
}