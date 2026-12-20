# Solus Hyper Mac

**Hyprland + Noctalia + Quickshell com visual macOS Sequoia (escuro) para o Solus Linux, todo em PT-BR.**

Barra fina flutuante com Tux e menu Arquivo/Editar/Visualizar/Ir/Janela/Ajuda, mesas numeradas, dock fina,
Central de Controle, Alt+Tab lateral com miniaturas ao vivo, Spotlight, Configurações com ícones coloridos,
temas Colloid, cursor WhiteSur, Kitty e fastfetch com o logo do Solus em ASCII.

![Área de trabalho](capturas/area-de-trabalho.png)

## Instalar (um comando)

Abra o terminal do Solus recém-instalado (Budgie, GNOME, Plasma ou XFCE), cole a linha abaixo, digite sua
senha uma vez e responda **S**:

```bash
curl -fsSL https://raw.githubusercontent.com/Mendes-Cejota/solus-hyper-mac/main/instalar.sh | bash
```

Quando terminar: **reinicie o computador e, na tela de login, escolha "Hyprland"**.
O seu desktop de antes continua lá, na mesma tela de login, como reserva.

Prefere clonar?

```bash
git clone https://github.com/Mendes-Cejota/solus-hyper-mac && cd solus-hyper-mac && ./instalar.sh
```

Opções do `instalar.sh`:

| Opção | O que faz |
|---|---|
| `--sim` | não pergunta "Continuar?" |
| `--simular` | mostra tudo o que faria, sem mudar nada e sem pedir senha |
| `--so-usuario` | pula as etapas de root (pacotes, driver, sistema): só temas, compilação e configs |
| `--ajuda` | ajuda |

O log completo de cada execução fica em `~/.local/share/solus-hyper-mac/logs/`.

## Capturas

| Central de Controle | Alt+Tab | Spotlight (SUPER+D) |
|---|---|---|
| ![Central de Controle](capturas/central.png) | ![Alt+Tab](capturas/alttab.png) | ![Spotlight](capturas/spotlight.png) |

| Configurações (SUPER+I) | Kitty + fastfetch (SUPER+T) |
|---|---|
| ![Configurações](capturas/configuracoes.png) | ![fastfetch](capturas/fastfetch.png) |

## Requisitos

- **Solus** (qualquer edição) atualizado, com o kernel `linux-current` (o padrão).
- Usuário administrador (que pode usar `sudo`). **Não rode como root.**
- Internet (uns 2 GB de downloads entre atualização, pacotes, temas e fontes).
- GPU AMD, Intel ou NVIDIA. Com NVIDIA, o driver é instalado automaticamente.

## O que o instalador faz

São 10 etapas numeradas, com log:

1. **Confere** se é Solus, se há internet, e pede a senha do `sudo` **uma vez** (mantida viva só enquanto o
   instalador roda; nenhum sudo sem senha é criado).
2. **Atualiza o sistema** (`eopkg up`).
3. **Driver de vídeo:** se houver GPU NVIDIA, instala `nvidia-open-current` (Turing ou mais nova; senão o
   `nvidia-580-glx-driver-current`, com o outro como alternativa), `egl-wayland`, VA-API, liga o
   `nvidia_drm.modeset=1` em `/etc/kernel/cmdline.d/` e roda `clr-boot-manager update`. AMD/Intel: nada a fazer.
4. **Pacotes:** Hyprland, Noctalia, Quickshell, portais, Kitty, fastfetch, grim/slurp, wl-clipboard, wtype,
   playerctl, ddcutil, PipeWire, NetworkManager, BlueZ, Nautilus, gnome-control-center, qt6ct, Kvantum, rofi,
   Firefox, Discord, fontes e as ferramentas para compilar. (VS Code e Spotify **não** são instalados.)
5. **Backup** das suas configs atuais e **temas**: Colloid GTK (`-c dark`, variantes default e Nord, `rimless`),
   ícones Colloid (default e Nord), Kvantum ColloidNord, cursor WhiteSur, fontes Inter 4.1 e JetBrainsMono Nerd.
6. **Compila** o que não existe no repositório do Solus: o plugin **hyprbars** (semáforo nas janelas), o
   **nwg-displays** 0.5.0 (app "Telas") e o **brightnessctl**.
7. **Copia as configurações**: Hyprland (config em Lua), Noctalia, shell Quickshell (barra, Central, Alt+Tab,
   atalhos), Kitty, fastfetch, GTK 3/4, Qt, scripts em `~/.local/bin`, atalhos `.desktop`, ícones das
   Configurações e papéis de parede (em `~/Imagens/Papéis de Parede`).
8. **Monitores:** lê as saídas conectadas em `/sys/class/drm`. Com 2 monitores, a mesa 7 fica no segundo e as
   demais no principal; resolução "preferred" e posição automática (ajuste fino no app Telas).
9. **Sistema:** grupo `i2c` + módulo `i2c-dev` (brilho de monitor externo), serviços Bluetooth e
   NetworkManager, e a sessão **Hyprland** na tela de login (o desktop atual **não** é removido).
10. **Aplica** tema, ícones, cursor e fontes (gsettings) e confere a config (`Hyprland --verify-config` e
    `noctalia config validate`).

Rodar de novo é seguro: o que já está instalado é pulado, nada é duplicado e um backup novo é feito antes de
copiar as configs.

## Atalhos

SUPER = tecla Windows. `SUPER + /` mostra todos os atalhos na tela.

| Atalho | Ação |
|---|---|
| `SUPER + T` | Terminal (Kitty) |
| `SUPER + D` | Spotlight (buscar aplicativos) |
| `SUPER + C` | Central de Controle |
| `ALT + TAB` / `ALT + SHIFT + TAB` | Alternar janelas (Alt+Tab lateral) |
| `SUPER + E` | Arquivos |
| `SUPER + B` | Navegador |
| `SUPER + I` | Configurações |
| `SUPER + Q` | Fechar janela |
| `SUPER + SHIFT + F` | Tela cheia |
| `SUPER + M` | Maximizar |
| `SUPER + F` | Flutuar / lado a lado |
| `SUPER + H` / `SUPER + SHIFT + H` | Minimizar / mostrar minimizadas |
| `SUPER + SHIFT + C` | Centralizar janela flutuante |
| `SUPER + 1…9` | Ir para a mesa 1…9 |
| `SUPER + SHIFT + 1…9` | Mover a janela para a mesa 1…9 |
| `SUPER + roda do mouse` | Mesa seguinte / anterior |
| `SUPER + CTRL + setas` | Redimensionar janela |
| `SUPER + arrastar` (botão esquerdo / direito) | Mover / redimensionar janela |
| `SUPER + SHIFT + 4` / `SUPER + SHIFT + 3` | Capturar área / tela inteira |
| `SUPER + V` | Histórico da área de transferência |
| `SUPER + W` | Imagem de fundo |
| `SUPER + N` | Não Perturbe |
| `SUPER + SHIFT + M` | Espelhar telas (liga/desliga) |
| `SUPER + SHIFT + B` | Mostrar/ocultar a barra |
| `SUPER + S` / `SUPER + ,` | Painel / configurações do Noctalia |
| `SUPER + L` | Bloquear a tela |
| `SUPER + SHIFT + E` | Sair / reiniciar / desligar |
| `SUPER + /` | Todos os atalhos |

## Como desfazer

```bash
~/.local/share/solus-hyper-mac/desinstalar.sh
```

Restaura as configs de **antes da primeira instalação** e guarda as do rice em
`~/.local/share/solus-hyper-mac/backups/removido-<data>` (nada é apagado). Use `--tudo` para remover também os
temas, cursor, fontes e plugins baixados, e `--backup <pasta>` para restaurar outro backup.
Drivers e pacotes continuam instalados; no fim o desinstalador mostra os comandos para removê-los, se quiser.
Depois, saia da sessão e entre de novo no seu desktop de antes.

## Limitações conhecidas

- **O menu da barra não é um menu global de verdade.** Arquivo/Editar/Visualizar/Ir/Janela/Ajuda têm as mesmas
  ações para todos os apps (novo terminal, copiar/colar via atalho de teclado, mover janela de mesa, tela cheia
  etc.). O Wayland/Hyprland não expõe os menus de cada aplicativo.
- **hyprbars** (semáforo nas janelas) é compilado para a versão exata do Hyprland. Depois de um
  `eopkg up` que atualize o Hyprland, rode o instalador de novo para recompilar (o resto continua funcionando
  sem o plugin). Apps que desenham a própria barra (GNOME, Firefox, Discord) ficam sem o semáforo extra.
- **Configurações** é o gnome-control-center rodando dentro do Hyprland: o painel Telas abre o nwg-displays e o
  de imagem de fundo abre o Noctalia; painéis que dependem do GNOME Shell podem não fazer efeito.
- **Brilho** de monitor externo via DDC/CI (ddcutil): só funciona se o monitor tiver DDC/CI ligado no menu dele.
- **Teclado:** a config original é ABNT2; o instalador usa o layout configurado no sistema, se for outro.
- **Monitores:** o layout exato (75 Hz + 165 Hz) só é usado com a combinação HDMI-A-1 + DP-2 da máquina
  original; nos outros casos é gerada uma config automática. Ajuste no app Telas.

## Solução de problemas

**A sessão Hyprland não aparece na tela de login.**
- Confira se existe `/usr/share/wayland-sessions/hyprland.desktop`.
- GDM: se `/etc/gdm/custom.conf` tiver `WaylandEnable=false`, comente essa linha. Com NVIDIA, o GDM pode esconder
  sessões Wayland por causa de `61-gdm.rules`; para liberar: `sudo ln -s /dev/null /etc/udev/rules.d/61-gdm.rules`
  e reinicie.
- LightDM: confira se `sessions-directory` inclui `/usr/share/wayland-sessions`.
- O resumo final do instalador avisa quando detecta um desses casos.

**NVIDIA: tela preta ou o Hyprland não abre.**
- Rode `cat /proc/cmdline` e confira `nvidia_drm.modeset=1`. Se faltar:
  `sudo clr-boot-manager update` e reinicie.
- `nvidia-smi` deve listar a placa. Se não listar, confira se o kernel é o `linux-current` (`uname -r` termina em
  `.current`): o Solus só empacota o driver NVIDIA para ele.
- O seu desktop de antes continua na tela de login para você voltar e corrigir.

**Algo deu errado na instalação.** O resumo final lista o que falhou; o log completo está em
`~/.local/share/solus-hyper-mac/logs/`. Corrigido o problema, é só rodar o instalador de novo.

## Créditos

[Hyprland](https://hyprland.org), [Noctalia](https://github.com/noctalia-dev/noctalia-shell),
[Quickshell](https://quickshell.org), temas [Colloid](https://github.com/vinceliuice/Colloid-gtk-theme) e cursor
[WhiteSur](https://github.com/vinceliuice/WhiteSur-cursors) de vinceliuice, [Inter](https://rsms.me/inter/),
[JetBrainsMono Nerd Font](https://www.nerdfonts.com), [nwg-displays](https://github.com/nwg-piotr/nwg-displays),
[brightnessctl](https://github.com/Hummer12007/brightnessctl). Visual inspirado no macOS; nenhum arquivo da
Apple é usado.

## Licença

[MIT](LICENSE)
