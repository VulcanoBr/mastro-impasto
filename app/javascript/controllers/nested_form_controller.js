import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["target", "template"]
  static values = { wrapperSelector: String }

  OLD_add(e) {
    e.preventDefault()

    // O truque: Pega o HTML do template e substitui o placeholder 'NEW_RECORD'
    // por um timestamp único (para o Rails não confundir os IDs)
    const content = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, new Date().getTime())
    
    // Insere o novo formulário dentro da div alvo
    this.targetTarget.insertAdjacentHTML('beforeend', content)
  }

  OLD_remove(e) {
    e.preventDefault()

    // Encontra o elemento pai (o wrapper do item)
    const wrapper = e.target.closest('.nested-form-wrapper')

    // Se é um item novo que ainda não foi salvo no banco, apenas remove do DOM
    if (wrapper.dataset.newRecord === "true") {
      wrapper.remove()
    } else {
      // Se já existe no banco, esconde e marca o input _destroy como 1
      wrapper.style.display = 'none'
      wrapper.querySelector("input[name*='_destroy']").value = 1
    }
  }

  add(e) {
    e.preventDefault()
    const content = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, new Date().getTime().toString())
    this.targetTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(e) {
    e.preventDefault()
    const wrapper = e.target.closest(this.wrapperSelectorValue)
    if (wrapper.dataset.newRecord === "true") {
      wrapper.remove()
    } else {
      wrapper.querySelector("input[name*='_destroy']").value = "1"
      wrapper.style.display = "none"
    }
  }
}