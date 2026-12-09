# Portal de Transparência e Participação Cidadã — FBD (UFC 2026.2)

Repositório da Segunda Entrega do projeto da disciplina **Fundamentos de Bancos de Dados** (Prof.ª Lívia Almada — Turma T04).

* **Tema:** Portal de Transparência e Participação Cidadã (Controle Social e Transparência Pública)
* **Equipe:**
  * **Ariel Andrade** (`RF11`–`RF20`)
  * **Moaci Costa** (`RF01`–`RF10`)

---

## 📁 Estrutura do Repositório (Contribuições Identificadas)

```text
conexao-bd/
├── sql/
│   ├── schema.sql                       # DDL completo (25 tabelas, constraints CHECK/UNIQUE/FK e 2 views)
│   └── seed.sql                         # Povoamento inicial para testes em instalação limpa
├── python/
│   ├── CRUD-usuario-ariel.ipynb         # Interface CRUD individual — Ariel Andrade (tabela usuario)
│   ├── CRUD-orgao-moaci.ipynb           # Interface CRUD individual — Moaci Costa (a ser adicionada)
│   ├── CRUD-panel.ipynb                 # Template original da disciplina
│   ├── requirements.txt                 # Dependências Python
│   └── .env-example                     # Modelo de variáveis de ambiente
├── docs/                                # Diagramas (.drawio / PDFs) e Relatório da Etapa 2
├── GUIA_MOACI.md                        # Guia passo a passo de configuração para o colaborador
└── README.md
```

---

## ⚙️ Pré-requisitos

* **Python 3.10+** e `ipykernel`
* **PostgreSQL 16+** (com pgAdmin 4 ou `psql`)
* **Git**

---

## 🚀 Como Configurar e Executar do Zero

### 1. Clonar o repositório (Windows)
Como o template original contém `assets/con.png` (nome reservado no Windows), use os comandos abaixo no PowerShell para clonar sem erros:

```powershell
git clone https://github.com/arielandradv/conexao-bd.git
cd conexao-bd
git config core.protectNTFS false
git restore --source=HEAD -- README.md jdbc-dao python sql docs GUIA_MOACI.md
git reset
```

### 2. Criar e povoar o banco de dados no PostgreSQL
1. No **pgAdmin 4** (ou terminal `psql`), crie um banco vazio chamado **`portal_transparencia`**.
2. Execute o script **`sql/schema.sql`** (cria todas as 25 tabelas, chaves primárias/estrangeiras, restrições de integridade e 2 views).
3. Execute o script **`sql/seed.sql`** (insere os dados iniciais em todas as tabelas e valida as views).

### 3. Configurar o ambiente Python e o `.env`
Entre na pasta `python`, crie o ambiente virtual e instale as dependências:

```powershell
cd python
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
pip install ipykernel
```

Crie o arquivo **`python/.env`** (baseado em `.env-example`) com as credenciais do seu PostgreSQL local:

```env
DB_HOST=localhost
DB_NAME=portal_transparencia
DB_USER=postgres
DB_PASS=sua_senha_aqui
```

### 4. Executar as Interfaces CRUD Individuais

* **Interface do Ariel Andrade (`usuario`):**
  ```powershell
  panel serve CRUD-usuario-ariel.ipynb --autoreload --show
  ```
* **Interface do Moaci Costa:**
  ```powershell
  panel serve CRUD-<tabela>-moaci.ipynb --autoreload --show
  ```

---

## 👥 Divisão das Contribuições

| Integrante | Contribuições Coletivas e Individuais |
| :--- | :--- |
| **Ariel Andrade** | Modelagem ER e mapeamento relacional do módulo de Usuários/Herança, Participação Cidadã, Moderação e Documentos (`RF11`–`RF20`); revisão dos scripts `schema.sql` e `seed.sql`; **interface individual `CRUD-usuario-ariel.ipynb`** com validações de campos obrigatórios, e-mail único, senha ≥ 8 caracteres e integridade referencial (`FK`/`RN25`). |
| **Moaci Costa** | Modelagem ER e mapeamento relacional do módulo Institucional, Projetos, Localidades, Financeiro e Contratos (`RF01`–`RF10`); revisão do esquema relacional e povoamento; **interface individual CRUD** em tabela distinta do projeto (`orgao` ou `projeto`). |
