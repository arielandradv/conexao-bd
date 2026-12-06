# Guia de Configuração e Trabalho — Moaci

Repositório do projeto: `https://github.com/arielandradv/conexao-bd.git`  
*(Antes de começar, peça ao Ariel para te adicionar como **Collaborator** nas configurações do repositório no GitHub.)*

---

## 1. Pré-requisitos na máquina

1. **Git** instalado.
2. **Python 3** instalado.
3. **PostgreSQL + pgAdmin 4** instalado (https://www.enterprisedb.com/downloads/postgres-postgresql-downloads — durante a instalação, anote a **senha** do usuário `postgres` e deixe a porta padrão `5432`).

---

## 2. Clonar o repositório (atenção ao Windows!)

O repositório original da professora tem uma imagem chamada `assets/con.png`. Como `con` é um nome reservado no Windows, o `git clone` dá erro na hora de extrair os arquivos. Para contornar isso, rode os comandos abaixo em sequência no PowerShell:

```powershell
git clone https://github.com/arielandradv/conexao-bd.git
cd conexao-bd
git config core.protectNTFS false
git restore --source=HEAD -- README.md jdbc-dao python sql GUIA_MOACI.md
git reset
```

---

## 3. Configurar o ambiente Python (`venv`)

Entre na pasta `python`, crie o ambiente virtual e instale as dependências:

```powershell
cd python
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
pip install ipykernel
```

*(Se o PowerShell bloquear o `Activate.ps1`, rode uma única vez `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` ou use `.\venv\Scripts\activate.bat`.)*

---

## 4. Criar e popular o Banco de Dados no pgAdmin 4

1. Abra o **pgAdmin 4** → expanda **Servers** → clique em **PostgreSQL** e digite sua senha.
2. Botão direito em **Databases** → **Create** → **Database...** → nome: `portal_transparencia` → **Save**.
3. Clique com o botão direito em **`portal_transparencia`** → **Query Tool**.
4. Abra e execute (`F5`) primeiro o arquivo **`sql/schema.sql`**.
5. Em seguida, abra e execute (`F5`) o arquivo **`sql/seed.sql`** (ele popula todas as 25 tabelas com dados de teste).

---

## 5. Criar o arquivo `.env`

Dentro da pasta `conexao-bd\python`, crie um arquivo chamado **`.env`** (sem `.txt` no final) com a **sua** senha do PostgreSQL:

```env
DB_HOST=localhost
DB_NAME=portal_transparencia
DB_USER=postgres
DB_PASS=SUA_SENHA_AQUI
```

*(Não se preocupe: o `.gitignore` já protege o `.env` e o `venv/` para não irem para o GitHub.)*

---

## 6. Testar se tudo está funcionando

Com o `venv` ativado e dentro da pasta `python`, rode o notebook já pronto:

```powershell
panel serve CRUD-usuario.ipynb --autoreload --show
```

Se abrir no navegador mostrando a tabela de usuários do `seed.sql`, está tudo 100% configurado!

---

## 7. Suas tabelas (`RF01`–`RF10`)

Use o `python/CRUD-usuario.ipynb` como molde (mantenha-o intacto e faça cópias dele na própria pasta `python/`), alterando apenas os **widgets de entrada** e as **queries SQL** para cada tabela abaixo:

1. `CRUD-localidade.ipynb`
2. `CRUD-orgao.ipynb`
3. `CRUD-categoria.ipynb`
4. `CRUD-projeto.ipynb`
5. `CRUD-projeto_localidade.ipynb`
6. `CRUD-atualizacao_andamento.ipynb`
7. `CRUD-recurso.ipynb`
8. `CRUD-fornecedor.ipynb`
9. `CRUD-fornecedor_telefone.ipynb`
10. `CRUD-contrato.ipynb`
11. `CRUD-despesa.ipynb`

---

## 8. Como subir seus CRUDs no GitHub (IMPORTANTE!)

**Nunca rode `git add .`** (para o Git do Windows não marcar a pasta `assets/` como deletada por causa do `con.png`).  
Adicione sempre apenas os arquivos que você criou ou editou:

```powershell
cd ..   # voltar para a raiz conexao-bd
git pull origin main
git add python/CRUD-*.ipynb
git commit -m "feat: adiciona CRUDs de RF01-RF10"
git push origin main
```
