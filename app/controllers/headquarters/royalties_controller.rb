# app/controllers/headquarters/royalties_controller.rb
module Headquarters
  class RoyaltiesController < ApplicationController
    skip_before_action :set_tenant # Matriz acessa dados globais

    def index
      # Filtro de data (Padrão: mês atual)
      @start_date = params[:start_date].present? ? params[:start_date].to_date : Time.current.beginning_of_month
      @end_date = params[:end_date].present? ? params[:end_date].to_date : Time.current.end_of_month
      @range = @start_date.beginning_of_day..@end_date.end_of_day

      # Busca todas as contas ativas
      @accounts = Account.where(active: true)

      # Cálculo consolidado por loja
      # Usamos .unscoped para ignorar o isolamento de tenant
      @report_data = @accounts.map do |account|
        revenue_cents = Order.unscoped
                             .where(account_id: account.id, created_at: @range, status: :completed)
                             .sum(:total_cents)
        
        {
          account: account,
          gross_revenue: revenue_cents / 100.0,
          royalty_amount: (revenue_cents / 100.0) * (account.royalty_rate / 100.0)
        }
      end

      @total_network_revenue = @report_data.sum { |d| d[:gross_revenue] }
      @total_royalties_due = @report_data.sum { |d| d[:royalty_amount] }
    end
  end
end