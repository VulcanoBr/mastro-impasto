module ApplicationHelper
  # Retorna "active" se o controller atual bater com o nome passado
  def active_class(controller_name)
    params[:controller].include?(controller_name) ? 'active fw-bold' : ''
  end
end