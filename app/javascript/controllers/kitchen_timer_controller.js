import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { 
    start: String,    // Data de criação do pedido
    threshold: Number // Minutos para considerar "Atrasado" (ex: 30)
  }
  static targets = ["output", "card", "display"]

  connect() {
    this.startTime = new Date(this.startValue).getTime()
    this.update()
    // Atualiza a cada segundo
    this.timer = setInterval(() => this.update(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  update() {
    const now = new Date().getTime()
    const diff = now - this.startTime

    // Calcula horas, minutos e segundos
    const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
    const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))
    const seconds = Math.floor((diff % (1000 * 60)) / 1000)

    // Formata com zero à esquerda (ex: 05:04)
    const formatted = 
      (hours > 0 ? String(hours).padStart(2, '0') + ':' : '') +
      String(minutes).padStart(2, '0') + ':' +
      String(seconds).padStart(2, '0')

    this.outputTarget.textContent = formatted

    // Regra de Negócio: Se passar de X minutos (padrão 30), muda a cor do card
    // 30 min * 60s * 1000ms
    const alertTime = (this.thresholdValue || 30) * 60 * 1000
    
    if (diff > alertTime) {
      this.cardTarget.classList.remove('border-primary', 'border-secondary')
      this.cardTarget.classList.add('border-danger', 'border-3')
      this.outputTarget.classList.add('text-danger', 'animate-pulse')
    }
  }
}