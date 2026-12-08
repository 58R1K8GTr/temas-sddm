# Temas SDDM de Fantasia — Aurelia & Viridia

Coleção de temas SDDM (Qt 6 / QML) inspirados em fantasia silvestre, alternáveis diretamente pelo arquivo [`theme.conf`](theme.conf) e com suporte à extração automática de paleta via Matugen.

## Temas disponíveis

1. **`aurelia`** *(tema ativo padrão)*
   - **Papel de parede principal**: `wallhaven-ey5pro_1920x1080.png`
   - **Visual**: 28 vaga-lumes cintilantes que aparecem e somem suavemente pelo bosque, folha solta de bloco de notas manuscrita ([assets/fonts/Seagram_tfb.ttf](assets/fonts/Seagram_tfb.ttf)) com selo de cera e flor prensada, além do cartão de login estilo grimório em [assets/fonts/Cinzel.ttf](assets/fonts/Cinzel.ttf).
2. **`viridia`**
   - **Papel de parede principal**: `wallhaven-jexerw_1920x1080.png`
   - **Visual**: lanterna rústica balançando suavemente, cogumelos luminosos da floresta, selo verde-musgo no bloco de notas, esporos cintilantes e paleta verde-sálvia harmonizada com o riacho encantado.

## Como trocar de tema ou personalizar cores

Edite [`theme.conf`](theme.conf):

```ini
# Troque entre aurelia e viridia:
theme=aurelia
```

- **Papel de parede**: por padrão, cada tema usa sua imagem principal (`aureliaBackgroundImage` / `viridiaBackgroundImage`). Se ambos e `backgroundImage` estiverem vazios (ou falharem), exibe apenas [`assets/default-bg.png`](assets/default-bg.png).
- **Avatar do usuário**: se o usuário possuir foto de perfil real, ela é recortada perfeitamente dentro do círculo via `Canvas`. Quando o usuário não tem foto pessoal (ou o SDDM envia apenas `/usr/share/sddm/faces/.face.icon`), o tema exibe apenas seu brasão circular padrão, sem sobreposição.

## Sincronização com Matugen

```bash
# Atualiza as cores do tema ativo no theme.conf usando a imagem dele
./sync-matugen.sh

# Ou especifica o tema alvo
./sync-matugen.sh --theme viridia
```

## Pré-visualização e instalação

```bash
# Testar em janela antes de instalar
./preview.sh

# Instalar localmente (~/.local/share/sddm/themes/aurelia)
./install.sh --local

# Ou instalar no sistema (/usr/share/sddm/themes/aurelia)
./install.sh --system
```
