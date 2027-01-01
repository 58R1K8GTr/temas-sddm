# Temas SDDM — coleção de Aurelia, Viridia & Nocturna

Coleção de três temas SDDM (Qt 6 / QML) completamente independentes entre si, alternáveis pelo campo `theme=` no arquivo [`theme.conf`](theme.conf). Distribuído sob licença copyleft ([COPYING](COPYING)).

## Temas disponíveis

1. **`aurelia`**
   - **Papel de parede fixo**: [`assets/wallpapers/wallhaven-ey5pro_1920x1080.png`](assets/wallpapers/wallhaven-ey5pro_1920x1080.png)
   - **Estilo**: fantasia silvestre dourada com **folha solta de bloco de notas manuscrita** ([Seagram_tfb.ttf](assets/fonts/Seagram_tfb.ttf)) no canto superior esquerdo, cartão na lateral direita em [Cinzel.ttf](assets/fonts/Cinzel.ttf), botões com borda dourada e **28 vaga-lumes amarelos**.
2. **`viridia`**
   - **Papel de parede fixo**: [`assets/wallpapers/wallhaven-jexerw_1920x1080.png`](assets/wallpapers/wallhaven-jexerw_1920x1080.png)
   - **Estilo**: traço escuro contornado e console `"SPIRITS"` — **monitor LCD retrô com musgo** no canto superior esquerdo, terminal portátil na lateral direita em `Roboto Mono`, botões táteis estilo cartucho, **rajadas de vento periódicas com folhas caindo, samambaias e plantas balançando** e **28 vaga-lumes verdes**.
3. **`nocturna`**
   - **Papel de parede fixo**: [`assets/wallpapers/wallhaven-0wxo3r_1920x1080.png`](assets/wallpapers/wallhaven-0wxo3r_1920x1080.png)
   - **Estilo**: **catedral gótica sob a tempestade** — atmosfera sombria com relâmpagos distantes, névoa costeira, chuva fria e corvos planando; relógio em arco gótico lancetado no canto superior esquerdo; santuário de login ampliado na lateral direita com **rosácea de catedral, arco gótico com castiçais, ferragens nos 4 cantos, divisor ornamental, tipografia legível (`NocturnaGothic` / `Cinzel`)** e botões de ferro forjado.

## Configuração geral ([`theme.conf`](theme.conf))

- `theme=aurelia`, `theme=viridia` ou `theme=nocturna` para alternar entre os temas.
- `enableAnimations=true` (ou `false` para desativar vaga-lumes, vento, relâmpagos e partículas).
- As cores gerais (`bgColor`, `surfaceColor`, ..., `accentColor`) podem ficar vazias para usar a paleta nativa de cada tema.
- O avatar do usuário é recortado dentro da moldura via `Canvas`, ignorando `/usr/share/sddm/faces/.face.icon` para exibir o brasão padrão do tema apenas quando não há foto pessoal.

## Descobrir cores do wallpaper com Matugen

O script [`matugen-colors.sh`](matugen-colors.sh) usa o `matugen` apenas para extrair e mostrar as cores hexadecimais do wallpaper (sem alterar o `theme.conf`):

```bash
# Mostra a paleta do tema ativo no theme.conf
./matugen-colors.sh

# Mostra a paleta de um tema específico ou de todos os 3 temas
./matugen-colors.sh --theme nocturna
./matugen-colors.sh --all

# Ou de qualquer imagem
./matugen-colors.sh --image ./assets/wallpapers/wallhaven-0wxo3r_1920x1080.png
```

## Pré-visualização e instalação

```bash
./preview.sh
./install.sh --local
```
