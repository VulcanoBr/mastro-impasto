# app/controllers/headquarters/leads_controller.rb
module Headquarters
  class LeadsController < ApplicationController
    
    skip_before_action :set_tenant # Matriz não precisa de tenant
    before_action :set_lead, only: [:show, :update, :destroy]

    def index
      authorize :headquarters, :index? 
      @leads = Lead.order(created_at: :desc)
    end

    def show; end

    def update
      @lead = Lead.find(params[:id])
      if @lead.update(status: params[:status])
        redirect_to headquarters_leads_path, notice: "Status do lead atualizado!"
      else
        render :show, status: :unprocessable_entity
      end
    end

    def destroy
      @lead.destroy
      redirect_to headquarters_leads_path, notice: "Lead removido permanentemente."
    end

    private

    def set_lead
      @lead = Lead.find(params[:id])
    end

    def lead_params
      params.require(:lead).permit(:name, :email, :city, :notes)
    end

    def authorize_admin!
      authorize :headquarters, :index?
    end
  end
end