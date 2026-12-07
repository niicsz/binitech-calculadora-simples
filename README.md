# Calculadora do Simples Nacional (BiniTech)

Imagem Docker da [calculadora-rtc-simples-nacional](https://github.com/ReceitaFederal/calculadora-rtc-simples-nacional) da Receita Federal, usada pelo BiniTech-Fiscal para calcular o IBS e a CBS das notas das lojas do Simples Nacional (NT 2026.005).

A imagem não traz código próprio:
- clona as duas calculadoras da Receita nas versões fixadas no `Dockerfile`, com a tag e o commit conferidos;
- gera o banco SQLite com os scripts Flyway da [calculadora-rtc-regime-regular](https://github.com/ReceitaFederal/calculadora-rtc-regime-regular);
- roda os testes da Receita e empacota a API.

| Versão fixada | Tag | Commit |
|---|---|---|
| calculadora-rtc-simples-nacional | 1.0.2 | f90b652 |
| calculadora-rtc-regime-regular | 1.7.3 | 3542414 |

## Uso

A API roda no perfil `offline`, na porta 8082, com o contexto `/api`. Ela só é exposta na rede interna do compose de produção, sem domínio público.

```bash
docker build -t calculadora-simples .
docker run --rm -p 8082:8082 calculadora-simples
curl http://localhost:8082/api/versao
```

## Atualização

O workflow **Novas versões da Receita** confere todo dia as releases dos dois repositórios da Receita. Quando sai versão nova, ele abre uma issue com a tag e o commit para trocar no `Dockerfile`.

Merge na `main` → **CI** (imagem, teste de fumaça e Trivy) → **Produção** (publica `ghcr.io/niicsz/binitech-calculadora-simples:sha-<commit>` e faz o deploy na VPS quando `VPS_PRODUCAO` está ligado).

## Licença

As duas calculadoras são da Receita Federal, sob licença MIT. As licenças vão dentro da imagem, em `/app/licencas`.
