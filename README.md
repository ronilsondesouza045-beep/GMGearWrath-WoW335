# GM Gear Wrath — WoW 3.3.5a

Addon para **Game Masters** de World of Warcraft 3.3.5a (Wrath of the Lich King), criado para organizar e entregar equipamentos por **classe e especialização** com validações antes do envio.

> **Versão atual:** V9  
> **Criador:** @GMderken  
> **Facebook:** @ronisouza  
> **WhatsApp:** 21989024806

![Prévia do GM Gear Wrath](docs/preview.png)

## Destaques

- Interface integrada em **ESC → Interface → AddOns → GM Gear Wrath**
- Seleção por classe e especialização
- Kits Wrathful nível 80
- Set 5, extras, armas e gemas/encantos em áreas separadas
- Validação antes do envio
- Bloqueio contra envio duplicado para o mesmo personagem/GUID
- Histórico permanente de envios
- Função de desfazer itens enviados
- Proteção contra troca de alvo durante operações
- Contatos do criador dentro do próprio addon
- Compatível com cliente WoW **3.3.5a / Interface 30300**

## Download

A forma recomendada é usar a página **Releases** do GitHub e baixar:

`GMGearWrath_WoW335_V9.zip`

Também existe uma cópia pronta em:

`releases/GMGearWrath_WoW335_V9.zip`

## Instalação

1. Feche o World of Warcraft.
2. Baixe e extraia o ZIP.
3. Copie a pasta `GMGearWrath` para:

```text
World of Warcraft\Interface\AddOns\
```

4. Confirme que o arquivo abaixo existe:

```text
World of Warcraft\Interface\AddOns\GMGearWrath\GMGearWrath.toc
```

5. Abra o WoW 3.3.5a.
6. Entre com uma conta que tenha permissões de GM.
7. Abra:

```text
ESC → Interface → AddOns → GM Gear Wrath
```

## Estrutura

```text
GMGearWrath/
├── Core.lua
├── Data.lua
├── NativeUI.lua
├── NativeUI.xml
├── GMGearWrath.toc
└── README.txt
```

## Observações importantes

O addon foi criado para servidores que aceitam o comando `.additem` no padrão usado pelo projeto. Repack/core personalizado pode alterar o comportamento dos comandos.

O recurso **Desfazer** remove os mesmos Item IDs registrados pelo histórico. Para evitar remoção no personagem errado, mantenha selecionado o personagem correto quando o seu core exigir alvo selecionado.

Não apague as SavedVariables do addon se quiser preservar o histórico local de envios.

## Créditos e contato

**GM Gear Wrath**  
Criador: **@GMderken**  
Facebook: **@ronisouza**  
WhatsApp: **21989024806**

Projeto criado para a comunidade WoW 3.3.5a.
