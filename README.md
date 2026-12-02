# Monitoramento e Gestão de Indústria Automobilística (PostgreSQL)

Projeto Final da disciplina de **Banco de Dados** do curso de **Engenharia de Computação** (Faculdade de Engenharia Elétrica — Universidade Federal de Uberlândia).

- **Aluna:** Ana Flávia de Oliveira (`12411ECP025`)
- **Professor:** Márcio Jose Cunha
- **SGBD:** PostgreSQL 17 (pgAdmin 4)

---

## Objetivo

Estruturar e gerenciar os dados operacionais de uma indústria automobilística de ponta a ponta, permitindo:
- Organizar plantas industriais, linhas de produção, equipamentos e sensores;
- Registrar leituras contínuas com controle de fuso horário (`TIMESTAMPTZ`) e precisão numérica (`NUMERIC(12,2)`);
- Gerar alertas automáticos via **Trigger** quando uma leitura ultrapassa os limites operacionais configurados;
- Registrar manutenções preventivas e corretivas associadas a técnicos responsáveis (com tratamento de exceções em **Procedure**);
- Aplicar controle de acesso baseado em perfis (**menor privilégio**) e autenticação `scram-sha-256`;
- Garantir recuperação de dados por meio de **backup lógico e restauração validada**.

---

## Estrutura do Repositório

```text
monitoramento-industrial-postgresql/
├── README.md
├── .gitignore
├── docs/
│   ├── Relatorio_Projeto_Final_BD.pdf      # Relatório completo do projeto (modelagem, SQL e evidências)
│   └── roteiro_apresentacao.md             # Roteiro de apresentação presencial (8 a 10 min)
├── sql/
│   ├── Query_Gerais_do_Projeto.sql         # Script principal: DDL, cargas de exemplo, trigger, views, rotinas e roles
│   ├── 8_Consultas_SQL.sql                 # 8 consultas analíticas e operacionais
│   ├── Consultas_Views.sql                 # Consultas às views vw_alertas_detalhados e vw_resumo_leituras
│   ├── Fucoes_procedure.sql                # Funções, procedure registrar_manutencao e testes com ROLLBACK
│   ├── Usuarios_e_permissoes.sql           # Auditoria de privilégios e regras pg_hba_file_rules
│   ├── Teste_Operador.sql                  # Validação de acesso do perfil operador
│   └── Teste_Usuario_Somente_Leitura.sql   # Validação de acesso do perfil somente_leitura
└── backup/
    └── backup_industrial_novo.sql          # Backup lógico em formato customizado do PostgreSQL
```

---

## Arquitetura do Banco de Dados

### Modelo Conceitual e Lógico (11 Tabelas — Normalizado até 3FN)

| Tabela | Chave Primária | Chaves Estrangeiras | Finalidade |
| :--- | :--- | :--- | :--- |
| `planta` | `id_planta` | — | Unidades industriais |
| `linha_producao` | `id_linha` | `id_planta` | Setores de produção vinculados às plantas |
| `equipamento` | `id_equipamento` | `id_linha` | Maquinário das linhas (ex.: robôs de montagem) |
| `tipo_sensor` | `id_tipo_sensor` | — | Classificação dos sensores (Temperatura, Vibração) |
| `unidade_medida` | `id_unidade` | — | Unidades de medição (`°C`, `mm/s`) |
| `sensor` | `id_sensor` | `id_equipamento`, `id_tipo_sensor`, `id_unidade` | Sensores instalados e limites de operação |
| `leitura` | `id_leitura` | `id_sensor` | Medições registradas com data/hora e qualidade |
| `alerta` | `id_alerta` | `id_leitura` (`UNIQUE`) | Ocorrências associadas a leituras fora dos limites |
| `tipo_manutencao` | `id_tipo_manutencao` | — | Classificação das intervenções (Preventiva, Corretiva) |
| `tecnico` | `id_tecnico` | — | Profissionais responsáveis pelas manutenções |
| `manutencao` | `id_manutencao` | `id_equipamento`, `id_tipo_manutencao`, `id_tecnico` | Histórico de manutenções (resolve N:N entre técnico e equipamento) |

### Integridade e Regras Físicas
- Identificadores automáticos via `BIGINT GENERATED ALWAYS AS IDENTITY`.
- Restrições `UNIQUE` em `equipamento.codigo`, `tipo_sensor.nome`, `unidade_medida.sigla`, `sensor.codigo`, `alerta.id_leitura` e `tipo_manutencao.nome`.
- Regras `CHECK`:
  - `sensor`: `limite_inferior <= limite_superior`
  - `manutencao`: `data_fim >= data_inicio`
  - `alerta`: `status IN ('aberto', 'em_analise', 'resolvido')`

---

## Views, Funções, Procedure e Trigger

- **Views:**
  - `vw_alertas_detalhados`: consolida `alerta`, `leitura`, `sensor`, `equipamento` e `unidade_medida`.
  - `vw_resumo_leituras`: agrega `COUNT`, `ROUND(AVG)`, `MIN` e `MAX` por sensor.
- **Funções SQL:**
  - `media_leituras_periodo(p_id_sensor, p_inicio, p_fim)`: média no intervalo `[p_inicio, p_fim)`.
  - `contar_alertas_abertos(p_id_equipamento)`: total de alertas com status `'aberto'` por equipamento.
- **Procedure (`PL/pgSQL`):**
  - `registrar_manutencao(...)`: insere manutenção tratando `foreign_key_violation` com mensagem amigável.
- **Trigger (`PL/pgSQL`):**
  - `trigger_verificar_limites` (`AFTER INSERT ON leitura`) + `verificar_limites_sensor()`: gera automaticamente um alerta (`severidade = 'alta'`, `status = 'aberto'`) quando `NEW.valor` está fora dos limites do sensor.

---

## Controle de Acesso e Segurança

Perfis implementados seguindo o **princípio do menor privilégio**:
- `admin_industrial`: administração completa no schema `public`.
- `operador`: `SELECT` em `leitura`, `alerta`, `sensor`; `INSERT` em `leitura` e `alerta` com `USAGE` nas respectivas sequências.
- `gestor`: `SELECT` apenas nas views `vw_alertas_detalhados` e `vw_resumo_leituras`.
- `somente_leitura`: `SELECT` em todas as tabelas, sem permissão de escrita ou exclusão.

Além disso, a execução da procedure `registrar_manutencao` foi revogada de `PUBLIC`, e a autenticação no `pg_hba.conf` utiliza `scram-sha-256`.

> **Nota sobre ambiente de testes:** o script `sql/Query_Gerais_do_Projeto.sql` cria as roles com senhas fictícias de laboratório acadêmico (`AdminTeste123`, `OperadorTeste123`, `GestorTeste123`, `LeituraTeste123`). Caso utilize em ambiente real, altere todas as credenciais.

---

## Backup e Restauração

O backup lógico em formato customizado encontra-se em `backup/backup_industrial_novo.sql` e foi restaurado e validado no banco `teste_restauracao_industrial`, preservando integralmente as contagens de registros (`10` equipamentos, `1` sensor, `6` leituras, `2` alertas e `2` manutenções).

### Como restaurar via `pg_restore`
```bash
createdb -U postgres teste_restauracao_industrial
pg_restore -U postgres -d teste_restauracao_industrial backup/backup_industrial_novo.sql
```
