# app/controllers/leads_controller.rb
class LeadsController < ApplicationController
  # Importante: Pular autenticação para permitir que visitantes se cadastrem
  skip_before_action :authenticate_user!
  skip_before_action :set_tenant

  def create
    @lead = Lead.new(lead_params)
    if @lead.save
      LeadMailer.welcome_email(@lead).deliver_later
      redirect_to root_path, notice: "Obrigado! Nossa equipe de expansão entrará em contato em breve."
    else
      redirect_to root_path, alert: "Houve um erro ao enviar sua solicitação. Verifique os dados."
    end
  end

  private

  def lead_params
    params.require(:lead).permit(:name, :email, :city, :notes)
  end
end