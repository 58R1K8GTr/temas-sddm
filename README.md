# Aurelia — Tema SDDM de Fantasia Silvestre

Tema SDDM (Qt 6 / QML) inspirado em fantasia silvestre, com **folha solta de bloco de notas em escrita manual** para horas e data, adereços encantados (galhos com musgo e flores brancas, boneco talismã pendurado com movimento suave, espírito raposa luminosa, borboletas, selo de cera e vaga-lumes dourados) e **configuração exclusiva via `theme.conf` ou Matugen**.

## Destaques

- **Folha de bloco de notas solta**: papel pautado inclinado com perfuração de caderno, selo de cera, flor prensada e tipografia manuscrita ([assets/fonts/Seagram_tfb.ttf](assets/fonts/Seagram_tfb.ttf)) exibindo hora e data.
- **Adereços de fantasia**: galhos com musgo, talismã pendurado oscilando suavemente, espírito luminoso da floresta, borboletas e vaga-lumes animados.
- **Controle exclusivo por configuração**: cores hexadecimais e papel de parede são definidos apenas em [`theme.conf`](theme.conf) (sem controles na tela de login).
- **Papel de parede sem sobreposição**: quando `backgroundImage` está vazio (ou inválido), apenas a imagem padrão ([assets/default-bg.png](assets/default-bg.png)) é exibida; quando o usuário informa uma imagem válida em `backgroundImage`, a imagem padrão é ocultada completamente.
- **Sincronização automática com Matugen**: [`sync-matugen.sh`](sync-matugen.sh) extrai as cores da imagem configurada (ou passada por parâmetro) usando `matugen image ... --dry-run --json hex --source-color-index 0` e atualiza o [`theme.conf`](theme.conf).

## Como alterar cores e papel de parede

Edite o arquivo [`theme.conf`](theme.conf):

```ini
backgroundImage=/caminho/completo/sua-imagem.png
```

Ou sincronize automaticamente as cores com a imagem usando o Matugen:

```bash
# Usa a imagem definida em backgroundImage (ou assets/default-bg.png se estiver vazio)
./sync-matugen.sh

# Ou informa uma imagem e já define como papel de parede no theme.conf
./sync-matugen.sh --image /caminho/para/sua-imagem.png --set-wallpaper

# Apenas pré-visualizar as cores sem salvar
./sync-matugen.sh --dry-run
```

## Pré-visualização e instalação

```bash
# Testar na janela do sddm-greeter-qt6
./preview.sh

# Instalar localmente (~/.local/share/sddm/themes/aurelia)
./install.sh --local

# Ou instalar no sistema (/usr/share/sddm/themes/aurelia)
./install.sh --system
```
