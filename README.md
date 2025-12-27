🍕 Mastro Impasto SaaS - Gestão de Franquias

![alt text](https://img.shields.io/badge/Ruby_on_Rails_8-CC0000?style=for-the-badge&logo=ruby-on-rails&logoColor=white)

![alt text](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)

![alt text](https://img.shields.io/badge/Bootstrap_5.3.3-563D7C?style=for-the-badge&logo=bootstrap&logoColor=white)

O Mastro Impasto é uma solução SaaS completa para redes de pizzarias. Gerencia o ecossistema completo: do marketing e captação de novos franqueados à logística de insumos da Matriz, com controle rigoroso de estoque e lucratividade.
🏗️ Arquitetura e Multi-tenancy

O sistema utiliza isolamento de dados por subdomínio.

    Matriz (HQ): Acessada via domínio principal (lvh.me:3000). Gerencia o catálogo global e monitora a rede.

    Franquia (Tenant): Acessada via subdomínio (moema.lvh.me:3000). Cada loja possui seu próprio banco de usuários, estoque, clientes e financeiro.

### 🤝 Captação de Novos Parceiros (Marketing)

1. O visitante acessa a Landing Page e clica em **"Quero ser Franqueado"**.
2. Preenche o formulário de interesse.
3. O sistema salva o **Lead**, dispara um **E-mail de Boas-vindas** automático e notifica a Matriz.
4. O Admin visualiza o contato no painel e inicia o processo de expansão.

### 🧪 Tour Tecnológico

Deseja conhecer as funcionalidades sem precisar de login?
Acesse nossa [Página de Demonstração](http://localhost:3000/demonstration) e veja como o Mastro Impasto resolve os desafios reais de uma franquia.

🚀 Funcionalidades de Elite
🏢 Para a Matriz (Headquarters)

    Dashboard BI Global: Visualização do faturamento total da rede (GMV), ranking das melhores lojas e projeção de royalties.

    Logística B2B Avançada: Fluxo de aprovação de pedidos de suprimentos com travas de estoque. O estoque global da Matriz baixa automaticamente no despacho.

    Monitoramento de Inventário da Rede: Visão centralizada de quais lojas estão com estoque crítico, permitindo ações proativas de abastecimento.

    Auditoria (Logs): Rastreabilidade total via PaperTrail. A Matriz sabe quem alterou preços ou excluiu registros em qualquer unidade.

🏪 Para o Franqueado (Tenant)

    PDV Inteligente: Lançamento ágil de pizzas (inteiras ou meio-a-meio), bebidas e sobremesas. Busca de clientes por telefone integrada.

    KDS (Cozinha Digital): Tela touch para a cozinha com timers de espera coloridos (verde/amarelo/vermelho) para controle de atrasos.

    Gestão de Inventário (Kardex): Estoque categorizado (Insumos, Produtos Prontos e Embalagens). Histórico completo de cada grama que entra ou sai.

    Engenharia de Cardápio: Relatório de Lucratividade Real, calculando o CMV (Custo de Mercadoria Vendida) baseado na ficha técnica vs. preço de venda.

    Automação de Recebimento: Ao comprar um "Fardo de Coca-Cola" da Matriz, o sistema converte automaticamente para "6 unidades" no estoque local ao confirmar o recebimento.

🔄 Fluxos de Trabalho (Workflow)
📦 O Ciclo de Suprimentos (B2B)

Para garantir a segurança financeira, o sistema segue este fluxo:

    Pedido: Franqueado solicita itens do catálogo da Matriz (Pending).

    Aprovação: Matriz valida o pedido e reserva estoque (Approved).

    Cobrança: Matriz emite o financeiro (Awaiting Payment).

    Evidência: Franqueado anexa o comprovante de pagamento (via Active Storage).

    Confirmação: Matriz valida o comprovante e muda para Paid.

    Despacho: Matriz envia e baixa seu estoque global (Shipped).

    Integração: Franqueado clica em "Receber" e o estoque local aumenta automaticamente (Delivered).

🍕 O Ciclo da Pizza (Operacional)

    Venda: Pedido lançado no PDV.

    Produção: Aparece instantaneamente no KDS com timer zerado.

    Finalização: Cozinheiro clica em "Pronto".

    Baixa: O sistema consulta a Ficha Técnica, calcula a proporção de cada sabor e subtrai os ingredientes do estoque no exato momento da conclusão.

🛠️ Decisões Técnicas

    Rails 8: Utilizando as convenções mais modernas do framework.

    Service Objects: Lógicas complexas de estoque (DecrementStockService, ReceiveSupplyOrderService) isoladas para fácil manutenção.

    CurrentAttributes: Gestão segura de contexto (usuário e loja atual).

    PaperTrail: Auditoria de mudanças de preços e deleções perigosas.

    Active Storage: Gestão de documentos e comprovantes fiscais.

    Stimulus JS: Interatividade no KDS, timers e formulários dinâmicos.

💻 Como Instalar e Rodar
Pré-requisitos

    Ruby 3.3+

    PostgreSQL 14+

    Node.js & Yarn

Instalação

    Clone o projeto:
    code Bash

git clone https://github.com/VulcanoBr/mastro-impasto.git
cd mastro-impasto

Instale as dependências:
code Bash

bundle install
yarn install

Configure o Banco de Dados e Carga Inicial:
Este projeto possui uma tarefa mestre que limpa, configura e popula todo o ecossistema com dados reais de teste (vendas, estoque, usuários e matriz).
OBS: E necessário fazer ajustes no file database.yml. Estou usando a gem dotenv-rails.
code Bash

    rails db:create
    rails db:migrate
    rails mastro_impasto:setup

Rodando

Para que o Bootstrap e o JavaScript funcionem corretamente:
code Bash

bin/dev

🧪 Guia de Acesso para Testes

O sistema utiliza agora uma URL unificada. O redirecionamento para o painel correto (Matriz ou Franquia) é feito automaticamente com base no perfil do usuário logado.

Endereço Principal: http://localhost:3000
Passo a Passo:

    Acesse o site através da URL acima.

    Clique no botão Entrar (na barra de navegação) ou Login do Franqueado.

    Utilize uma das credenciais abaixo conforme o painel que deseja testar:

| Perfil de Acesso              | E-mail de Login     | Senha         | Destino Automático   |
| :---------------------------- | :------------------ | :------------ | :------------------- |
| **🏢 Administrador (Matriz)** | `admin@moema.com`   | `password123` | Painel Headquarters  |
| **🏪 Gerente (Franquia)**     | `gerente@moema.com` | `password123` | Dashboard da Unidade |

    💡 Nota de Arquitetura: O sistema identifica a qual unidade o usuário pertence através do vínculo no banco de dados, garantindo o isolamento total dos dados (Multi-tenancy) mesmo operando sob o mesmo domínio.

📚 Scripts Úteis

    Resetar Estoque da Matriz: Se você esvaziar o estoque global fazendo muitos testes, use:
    code Bash


    rails mastro_impasto:refill_matriz

## 📸 Screenshots

### Home

![Dashboard](public/images/home.png)

### Dashboard (Admin)

![Dashboard](public/images/dashboard_admin.png)

### Catalogo Produtos (Admin)

![Dashboard](public/images/catalogo.png)

### Faturamento Royalty (Admin)

![Dashboard](public/images/royalty.png)

### Inventario (Admin)

![Dashboard](public/images/inventario.png)

### Dashboard (Franqueado)

![Dashboard](public/images/dashboard_franqueado.png)

### Relatório de Desempenho (Franqueado)

![Dashboard](public/images/relatorio_desempenho.png)

### Gestão de Estoque (Franqueado)

![Dashboard](public/images/gestao_estoque.png)

### PDV(Venda) (Franqueado)

![Dashboard](public/images/pdv.png)

### Cardápio de Produtos (Franqueado)

![Dashboard](public/images/produtos.png)

📝 Licença

Este projeto é distribuído sob a licença MIT.

Mastro Impasto - Do campo à mesa, controle total. 🍕💎
