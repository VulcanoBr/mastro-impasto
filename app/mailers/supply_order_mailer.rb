class SupplyOrderMailer < ApplicationMailer
  default from: 'financeiro@mastroimpasto.com'

  def payment_issued(supply_order)
    @supply_order = supply_order
    @account = @supply_order.account
    @payment = @supply_order.payment
    @manager = @account.users.find_by(role: :manager)

    # 1. Gerar o PDF em memória para anexar
    pdf = WickedPdf.new.pdf_from_string(
      render_to_string(
        template: 'supply_orders/pdf_boleto', # Criaremos esta view
        layout: 'pdf', # Layout limpo sem navbar
        locals: { payment: @payment, order: @supply_order }
      )
    )

    # 2. Anexar o PDF ao e-mail
    attachments["boleto_pedido_#{@supply_order.id}.pdf"] = pdf

    # 3. Enviar o e-mail
    mail(
      to: @manager.email,
      subject: "🍕 Cobrança Emitida: Pedido de Suprimentos ##{@supply_order.id}"
    )
  end
end