# Ecotrack

Aplicativo mobile desenvolvido em **Flutter** com banco de dados **PostgreSQL** para monitoramento e estimativa de consumo energético (em kWh e R$) de aparelhos eletrônicos.

O sistema utiliza modelagem relacional com **especialização total e disjunta `(t, d)`**, distinguindo dois perfis de usuários — **Domicílio** (residencial) e **Empresa** (comercial) — e garantindo que cada conta gerencie exclusivamente os seus próprios equipamentos.

---

## Pré-requisitos

Para executar a aplicação em ambiente de desenvolvimento, certifique-se de ter instalado e configurado:

 **Flutter SDK** e **Dart SDK**
 **Visual Studio Code** (com as extensões oficiais **Flutter** e **Dart**)
 **Android Studio** (configurado com Android SDK e emulador, ou um dispositivo físico Android com Depuração USB ativada)
 **Docker** (para executar o container do PostgreSQL) ou uma instância local do **PostgreSQL**

---

##  Arquitetura do Projeto

O código-fonte foi estruturado em camadas dentro de `lib/` seguindo o princípio de **Separação de Responsabilidades**:

```text
lib/
 ├── models/       # Entidades de domínio e herança (Usuario, Domicilio, Empresa, Eletronico)
 ├── dao/          # Contratos (interfaces) e implementações SQL (persistência)
 ├── controller/   # Regras de negócio, cálculos de consumo e estado reativo (Provider)
 ├── pages/        # Telas da aplicação (Login, Tela Inicial, Cadastro de Usuário, Edição de Perfil, Eletrônicos e Meus Gastos)
 ├── components/   # Elementos visuais reutilizáveis (Menu lateral / Drawer)
 ├── utils/        # Rotas nomeadas e caminhos de assets centralizados
 └── database.dart # Ponto único de configuração e abertura de conexão com o PostgreSQL