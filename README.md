# Surface Duo — Jinsb Source (`builtin`)

Repositorio GitHub no formato oficial de **Sources** do Jinsb usando o novo tipo de pacote **`builtin`**.

## Requisitos minimos do Jinsb

- **Versao do Jinsb:** build compilado com suporte a pacotes `builtin` (`Sources.h`, `Sources.m`, `SourcesUI.m` atualizados) e com a Fase 1 (commit `a28422c`) integrada em `tweak_sources/MilkyWay/`.
- **Comportamento em versoes antigas do Jinsb:** versoes antigas exigem o campo `"script"` (JavaScript). Ao tentar instalar este pacote em um Jinsb antigo, o app exibira `"The package has no script."` e nao instalara o pacote.

## O que este pacote faz (e o que NAO faz)

- Registra `com.surface.duo` -> modulo nativo **ja incorporado** `MilkyWay`.
- Permite **ativar/desativar** a preferencia (`rl_tweak_set("MilkyWay", ...)`) pela aba Sources.
- Como os construtores nativos rodam em `rl_tweaks_start()`, mudancas de ativacao/desativacao entram em vigor no **proximo Inject ou reinicializacao do aplicativo**.
- **Atualizacoes da Source** atualizam apenas metadados do manifesto (`version`, `description`, `icon`). **Elas NAO atualizam codigo nativo.** Para atualizar o codigo do MilkyWay/DuoCore, e necessario recompilar e distribuir o app Jinsb.
- Ao remover o registro na aba Sources, o modulo `MilkyWay` e desativado e `com.surface.duo.json` e removido; o codigo compilado permanece no executavel.
- Nenhum codigo nativo e baixado ou executado da internet.

## SHA-256 do manifesto

- `packages/com.surface.duo-1.0.0.json`: `ecb6e696ac19910b7349098552e7fbe480a20a89e5dcb35acc012f62947f223c`

## Como adicionar ao Jinsb

1. Publique este repositorio no GitHub.
2. No Jinsb, abra **Sources** -> `+` e adicione:
   ```text
   https://raw.githubusercontent.com/<SEU_USUARIO>/<SEU_REPO>/main/
   ```

## Comandos Git para publicar

```bash
cd surface-duo-source
git init
git add .
git commit -m "Surface Duo 1.0.0 builtin Jinsb Source"
git branch -M main
git remote add origin https://github.com/<SEU_USUARIO>/<SEU_REPO>.git
git push -u origin main
```

## Compatibilidade-alvo

- iPhone 11 (`iPhone12,1`, `arm64e`), iOS 27 *(nao testado em dispositivo real)*.
- Sem restricao `only: "bar"` ou `only: "duo"`.
