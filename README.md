# Temas SDDM — Aurelia & Viridia

Coleção de dois temas SDDM (Qt 6 / QML) completamente independentes entre si, alternáveis pelo campo `theme=` no arquivo [`theme.conf`](theme.conf).

## Temas disponíveis

1. **`aurelia`** *(padrão)*
   - **Papel de parede fixo**: [`wallhaven-ey5pro_1920x1080.png`](wallhaven-ey5pro_1920x1080.png)
   - **Estilo**: fantasia silvestre dourada com **folha solta de bloco de notas manuscrita** ([Seagram_tfb.ttf](assets/fonts/Seagram_tfb.ttf)), cartão grimório em [Cinzel.ttf](assets/fonts/Cinzel.ttf) e **28 vaga-lumes apenas amarelos** que aparecem e somem suavemente.
2. **`viridia`**
   - **Papel de parede fixo**: [`wallhaven-jexerw_1920x1080.png`](wallhaven-jexerw_1920x1080.png)
   - **Estilo**: inspirado diretamente no traço escuro contornado e no console `"SPIRITS"` da arte — **monitor LCD retrô com tufos de musgo**, terminal portátil de login com fonte `Roboto Mono`, retrato arredondado em `Canvas`, lanterna e cogumelos luminosos contornados à mão e **28 esporos/vaga-lumes apenas verdes**.

## Configuração geral ([`theme.conf`](theme.conf))

O [`theme.conf`](theme.conf) mantém apenas **configurações gerais**:

- `theme=aurelia` (ou `theme=viridia`) para alternar entre os temas.
- As cores gerais (`bgColor`, `surfaceColor`, ..., `accentColor`) podem ficar vazias (cada tema usa sua paleta nativa) ou receber valores hexadecimais manuais / gerados pelo Matugen.
- Os papéis de parede são permanentes em cada tema e não são alteráveis via `theme.conf`.
- O avatar do usuário é recortado dentro da moldura via `Canvas`, ignorando o ícone genérico `/usr/share/sddm/faces/.face.icon` para exibir o brasão padrão apenas quando o usuário não tem foto pessoal.

## Sincronização com Matugen

```bash
# Gera cores gerais a partir da imagem permanente do tema ativo
./sync-matugen.sh

# Volta para a paleta nativa de cada tema (limpa as cores gerais)
./sync-matugen.sh --clear
```

## Pré-visualização e instalação

```bash
./preview.sh
./install.sh --local
```
