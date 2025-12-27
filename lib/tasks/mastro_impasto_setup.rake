namespace :mastro_impasto do
  desc "Popula o banco de dados com uma Franquia Completa, Matriz e Dados de Teste (Versão Final)"
  task setup: :environment do
    def log(msg); puts "🍕 #{msg}"; end
    def log_sub(msg); puts "   -> #{msg}"; end

    log "Iniciando processo de Setup Completo..."

    # ==============================================================================
    # 1. LIMPEZA TOTAL (USANDO TRUNCATE CASCADE)
    # ==============================================================================
    log "Limpando banco de dados com força total (Truncate Cascade)..."
    
    # Lista de todas as tabelas para resetar IDs e limpar dados
    tables = [
      'leads, stock_movements', 'payments', 'order_item_flavors', 'order_items', 
      'orders', 'customers', 'recipes', 'product_prices', 'products', 
      'sizes', 'categories', 'supply_order_items', 'supply_orders', 
      'supply_items', 'ingredients', 'users', 'accounts', 'active_storage_attachments',
      'active_storage_blobs', 'active_storage_variant_records'
    ]

    # Executa o comando SQL que limpa tudo e reinicia os IDs para 1
    ActiveRecord::Base.connection.execute("TRUNCATE TABLE #{tables.join(', ')} RESTART IDENTITY CASCADE")
    
    Current.account = nil

    ActiveRecord::Base.transaction do
      # ==============================================================================
      # 2. A MATRIZ (SUPPLY CHAIN CATALOGUE)
      # ==============================================================================
      log "Configurando a Matriz (Catálogo Global)..."
      
      supply_items_data = [
        { name: "Saco Farinha Premium (25kg)", price: 120.0, unit: "Saco", target: "Farinha de Trigo", qty: 25.0, t_unit: "kg", cat: :raw_material },
        { name: "Lata Molho Tomate (5kg)", price: 45.0, unit: "Lata", target: "Molho de Tomate", qty: 5.0, t_unit: "lt", cat: :raw_material },
        { name: "Queijo Mussarela (Pç 5kg)", price: 180.0, unit: "Peça", target: "Queijo Mussarela", qty: 5.0, t_unit: "kg", cat: :raw_material },
        { name: "Linguiça Calabresa (Pct 5kg)", price: 110.0, unit: "Pacote", target: "Calabresa", qty: 5.0, t_unit: "kg", cat: :raw_material },
        { name: "Caixa Ketchup Sachê (500un)", price: 35.0, unit: "Caixa", target: "Ketchup Sachê", qty: 500.0, t_unit: "un", cat: :raw_material },
        { name: "Pack Coca-Cola 2L (6un)", price: 54.0, unit: "Pack", target: "Coca-Cola 2L", qty: 6.0, t_unit: "un", cat: :finished_good, prod_name: "Coca-Cola 2L", prod_price: 16.0 },
        { name: "Pack Guaraná 2L (6un)", price: 48.0, unit: "Pack", target: "Guaraná 2L", qty: 6.0, t_unit: "un", cat: :finished_good, prod_name: "Guaraná 2L", prod_price: 14.0 },
        { name: "Fardo Água Mineral (12un)", price: 18.0, unit: "Fardo", target: "Água Mineral", qty: 12.0, t_unit: "un", cat: :finished_good, prod_name: "Água Mineral", prod_price: 5.0 },
        { name: "Caixa Brownies (24un)", price: 96.0, unit: "Caixa", target: "Brownie", qty: 24.0, t_unit: "un", cat: :finished_good, prod_name: "Brownie", prod_price: 12.0 },
        { name: "Fardo Caixa Pizza G (50un)", price: 80.0, unit: "Fardo", target: "Caixa Pizza G", qty: 50.0, t_unit: "un", cat: :packaging },
        { name: "Fardo Guardanapo (2000folhas)", price: 25.0, unit: "Fardo", target: "Guardanapo", qty: 2000.0, t_unit: "un", cat: :packaging }
      ]

      supply_items = supply_items_data.map do |item|
        SupplyItem.create!(
          name: item[:name], price: item[:price], unit: item[:unit],
          target_ingredient_name: item[:target], target_quantity: item[:qty],
          target_unit: item[:t_unit], stock_quantity: 1000.0
        )
      end
      log_sub "#{SupplyItem.count} itens criados na Matriz."

      # ==============================================================================
      # 3. FRANQUIA MOEMA (TENANT)
      # ==============================================================================
      log "Criando Franquia e Usuários..."
      moema = Account.create!(name: "Mastro Impasto Moema", subdomain: "moema", cnpj: "12.345.678/0001-90", royalty_rate: 5.0)
      
      User.create!([
        { name: "Admin Global", email: "admin@moema.com", password: "password123", role: :franchise_admin, account: moema },
        { name: "Gerente Moema", email: "gerente@moema.com", password: "password123", role: :manager, account: moema }
      ])
      Current.account = moema 

      cat_pizza = Category.create!(name: "Pizzas", account: moema)
      cat_bebida = Category.create!(name: "Bebidas", account: moema)
      cat_sobremesa = Category.create!(name: "Sobremesas", account: moema)

      sz_g = Size.create!(name: "Grande", slices: 8, multiplier: 1.0, account: moema)
      sz_m = Size.create!(name: "Média", slices: 6, multiplier: 0.8, account: moema)

      # Ingredientes da Loja
      supply_items_data.each do |s|
        Ingredient.create!(
          name: s[:target], unit: s[:t_unit], category: s[:cat], 
          stock_quantity: 0.0, minimum_quantity: (s[:qty] * 0.2), account: moema
        )
      end

      # ==============================================================================
      # 4. CRIAÇÃO DE PRODUTOS
      # ==============================================================================
      log "Criando Produtos do Cardápio..."
      pizzas = ["Calabresa", "Mussarela", "Portuguesa", "Margherita"]
      pizzas.each do |p_name|
        p = Product.create!(name: p_name, category: cat_pizza, account: moema)
        ProductPrice.create!(product: p, size: sz_g, price: 65.0)
        ProductPrice.create!(product: p, size: sz_m, price: 48.0)
        Recipe.create!(recipeable: sz_g, ingredient: Ingredient.find_by(name: "Farinha de Trigo"), quantity: 0.400)
      end

      supply_items_data.each do |item|
        if item[:prod_name]
          cat = item[:name].include?("Brownie") ? cat_sobremesa : cat_bebida
          p = Product.create!(name: item[:prod_name], category: cat, base_price: item[:prod_price], account: moema)
          Recipe.create!(recipeable: p, ingredient: Ingredient.find_by(name: item[:target]), quantity: 1.0)
        end
      end

      # ==============================================================================
      # 5. LOGÍSTICA (10 PEDIDOS)
      # ==============================================================================
      log "Simulando 10 Pedidos de Suprimentos..."
      10.times do |i|
        s_order = SupplyOrder.new(account: moema, status: :pending, notes: "Carga ##{i+1}")
        supply_items.sample(3).each do |s_item|
          s_order.supply_order_items.build(supply_item: s_item, quantity: rand(2..5), price_cents: s_item.price_cents)
        end
        s_order.save!
        s_order.calculate_total!
        
        # Fluxo Completo: Aprova -> Paga -> Envia -> Recebe
        s_order.approved!
        Payment.create!(supply_order: s_order, amount_cents: s_order.total_cents, due_date: 7.days.from_now, status: :paid, paid_at: Time.current)
        s_order.paid!
        Headquarters::ShipSupplyOrderService.new(s_order).call
        ReceiveSupplyOrderService.new(s_order).call
      end

      # ==============================================================================
      # 6. VENDAS (10 PEDIDOS)
      # ==============================================================================
      log "Gerando 10 Pedidos de Venda (PDV)..."
      customers = [
        Customer.create!(name: "Aline Ferreira", phone: "11911110001", address: "Rua A", account: moema),
        Customer.create!(name: "Bruno Lima", phone: "11922220002", address: "Rua B", account: moema)
      ]

      all_pizzas = Product.where(category: cat_pizza).to_a
      all_drinks = Product.where(category: cat_bebida).to_a

      10.times do |i|
        order = Order.new(customer: customers.sample, account: moema, status: :completed, payment_method: "pix", created_at: i.days.ago)
        p1, p2 = all_pizzas.sample(2)
        oi = order.order_items.build(size: sz_g, quantity: 1, price_cents: 6500)
        oi.order_item_flavors.build(product: p1)
        oi.order_item_flavors.build(product: p2)
        
        drink = all_drinks.sample
        oi_b = order.order_items.build(quantity: 1, price_cents: (drink.base_price_cents || 1500))
        oi_b.order_item_flavors.build(product: drink)

        order.save!
        order.calculate_total!
        Inventory::DecrementStockService.new(order).call
      end
    end

    log "----------------------------------------------------------------"
    log "✅ SETUP FINALIZADO COM SUCESSO!"
    log "----------------------------------------------------------------"
  end
end