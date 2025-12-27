// app/javascript/controllers/customer_search_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select"]

  search(event) {
    const searchTerm = event.target.value.toLowerCase()
    const options = this.selectTarget.options

    for (let i = 0; i < options.length; i++) {
      const text = options[i].text.toLowerCase()
      const isVisible = text.includes(searchTerm)
      
      // Se o termo de busca estiver no texto da opção, mostra ela
      options[i].style.display = isVisible ? "" : "none"
      
      // Se for uma busca exata por telefone e encontrar, já seleciona
      if (searchTerm.length > 7 && text.includes(searchTerm)) {
        this.selectTarget.value = options[i].value
      }
    }
  }
}