module OrdersHelper
  def pretty_order_item(item)
    # Se tem sabores (é uma pizza)
    if item.order_item_flavors.any?
      flavors = item.order_item_flavors.map { |f| f.product.name }.join(" / ")
      "#{flavors}"
    else
      # Caso seja um item simples (bebida ou produto único)
      # Aqui assumimos que se não tem flavors, tentamos pegar o produto direto ou o primeiro flavor
      # Ajuste conforme sua modelagem exata. No seed fizemos flavor para coca também.
      item.products.first&.name || "Item sem nome"
    end
  end

  def item_size_badge(item)
    return unless item.size
    
    # Cores diferentes para tamanhos diferentes para fácil identificação visual
    color_class = case item.size.name.downcase
                  when /gigante/ then 'bg-danger'
                  when /grande/ then 'bg-success'
                  when /média/, /media/ then 'bg-primary'
                  when /pequena/, /broto/ then 'bg-info text-dark'
                  else 'bg-secondary'
                  end
    
    tag.span(item.size.name, class: "badge #{color_class} me-2")
  end

  def status_badge_class(status)
    case status
    when 'kitchen' then 'bg-warning text-dark'
    when 'delivery' then 'bg-info text-white'
    when 'completed' then 'bg-success'
    when 'canceled' then 'bg-danger'
    else 'bg-secondary'
    end
  end

  def payment_method_text(method)
    { 'money' => 'Dinheiro', 'pix' => 'PIX', 'card' => 'Cartão' }[method] || method.upcase
  end

end