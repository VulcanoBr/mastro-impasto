// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"
import * as bootstrap from "bootstrap"

// 1. Configura o método de confirmação customizado do Turbo
Turbo.config.forms.confirm = (message, element) => {
  const dialog = document.getElementById("turbo-confirm")
  const messageElement = document.getElementById("turbo-confirm-message")
  
  messageElement.textContent = message
  dialog.showModal()

  return new Promise((resolve) => {
    dialog.addEventListener("close", () => {
      // O 'value="confirm"' no HTML do botão é o segredo aqui
      resolve(dialog.returnValue === "confirm")
    }, { once: true })
  })
}
    