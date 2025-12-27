# app/controllers/audit_logs_controller.rb
class AuditLogsController < ApplicationController
  def index
    # Buscamos as versões (logs) de objetos que pertencem à conta atual
    # O PaperTrail salva o ID do usuário em 'whodunnit'
    @versions = PaperTrail::Version.where(item_type: ['Order', 'ProductPrice', 'Product'])
                                   .order(created_at: :desc)
                                   .limit(100)
    
    # Filtramos manualmente para garantir o isolamento (Multi-tenancy)
    # Nota: Em sistemas gigantes, você adicionaria account_id na tabela de versões.
    @versions = @versions.select do |v|
      item = v.item_type.constantize.unscoped.find_by(id: v.item_id)
      item&.account_id == Current.account.id
    end
  end
end