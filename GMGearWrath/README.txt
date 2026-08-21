GM Gear Wrath V8 - WoW 3.3.5a
================================

V8 corrige somente a interface nativa do addon.
A logica de itens, historico, anti-duplicacao, envio e desfazer permanece no Core/Data da V7.

CORRECAO PRINCIPAL
- Interface > AddOns do WoW 3.3.5 usa um painel real de aproximadamente 413x428 UI units.
- A V7 usava controles de ate 585 de largura e por isso partes saiam da moldura.
- A V8 foi redesenhada dentro de 413x428, com margens seguras.
- A janela antiga GMGearWrathFrame e o historico antigo sao escondidos sempre que a UI nativa abre.

PAGINAS NATIVAS
GM Gear Wrath
  - Equipamentos
  - Historico
  - Configuracoes

EQUIPAMENTOS
- Detectar classe
- Classe / especializacao
- Pular equipado
- Completo / Set 5 / Extras / Armas / Gemas
- Lista rolavel de itens
- Validar / Enviar / Cancelar

SEGURANCA PRESERVADA
- Core.lua identico ao V7
- Data.lua identico ao V7
- Historico permanente preservado em GMGearWrathDB
- Bloqueio de duplicatas por GUID preservado
- Desfazer preservado

INSTALACAO
1. Feche o WoW.
2. Substitua Interface\AddOns\GMGearWrath pela pasta desta versao.
3. NAO apague SavedVariables se quiser manter o historico.
4. Abra ESC > Interface > AddOns > GM Gear Wrath.
