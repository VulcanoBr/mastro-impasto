import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Define um timer para recarregar a página a cada 60 segundos
    this.timer = setInterval(() => {
      window.location.reload()
    }, 60000)
    console.log("Dashboard: Auto-refresh ativo (60s)")
  }

  disconnect() {
    // Limpa o timer se o usuário sair da página
    clearInterval(this.timer)
  }
}