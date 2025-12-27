namespace :mastro_impasto do
  desc "Abastece o estoque global de todos os itens da Matriz para 500 unidades"
  task refill_matriz: :environment do
    
    puts "🏢 [Matriz] Iniciando abastecimento de emergência..."
    
    # SupplyItem não tem default_scope de conta, então acessamos diretamente
    items = SupplyItem.all

    if items.empty?
      puts "❌ Erro: Nenhum item de revenda cadastrado no catálogo da Matriz."
      puts "Execute 'rails mastro_impasto:setup' primeiro."
    else
      items.each do |item|
        old_stock = item.stock_quantity.to_f
        new_stock = 500.0
        
        item.update!(stock_quantity: new_stock)
        
        puts "   -> Item: #{item.name.ljust(30)} | De: #{old_stock.to_s.ljust(6)} | Para: #{new_stock}"
      end
      
      puts "----------------------------------------------------------------"
      puts "✅ SUCESSO: Todos os #{items.count} itens da Matriz agora possuem estoque para venda."
      puts "Agora você pode aprovar e enviar pedidos das franquias sem erros de estoque."
      puts "----------------------------------------------------------------"
    end
  end
end