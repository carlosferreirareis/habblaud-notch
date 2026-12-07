# Habblaud Notch

[English](README.md) · **Português**

O uso dos seus planos do **Claude, Codex e Gemini**, sempre na tela, num notch pequeno na borda do monitor. Para quem já usa o [Habblaud](https://github.com/marmottajr/habblaud).

![O notch aberto na borda direita, com o cartão do Claude](docs/notch-open.png)

<sub>Valores de exemplo. Anel interno = sessão de 5 horas, anel externo = semana. Verde, amarelo e vermelho conforme enche.</sub>

> Complemento não oficial, sem ligação com o Habblaud. Ele só lê o que o Habblaud já coleta no seu próprio computador.

## Instalar (1 minuto)

Abra o **PowerShell** (aperte a tecla Windows, digite `PowerShell`, Enter) e cole:

```powershell
irm https://raw.githubusercontent.com/carlosferreirareis/habblaud-notch/main/get.ps1 | iex
```

Pronto. Uma barrinha fina aparece na borda direita da tela, e ele abre sozinho toda vez que você entra no Windows, sem janela de console. **Rode o mesmo comando de novo quando quiser atualizar.**

Você pode ler o [get.ps1](get.ps1) antes; é curto. Ele baixa este repositório como ZIP para `%LOCALAPPDATA%\HabblaudNotch` e roda o [install.ps1](install.ps1).

<details>
<summary>Prefere fazer à mão?</summary>

Baixe o ZIP no botão verde **Code** (ou use `git clone`), descompacte numa pasta onde queira deixá-lo, e no PowerShell, dentro dessa pasta:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

</details>

**Para remover:** `powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\HabblaudNotch\uninstall.ps1"` (use `-RemoveSettings` para esquecer também a posição salva).

## Antes de instalar

Você precisa de três coisas, todas do Habblaud:

1. **Windows 10 ou 11.** Não instala mais nada; usa o PowerShell que já vem no Windows.
2. **Habblaud com o mod do Claude Code** (é o mod que registra o seu uso do Claude). Na pasta do Habblaud: `npm run mod:install`. Testado com o Habblaud 0.11.0.
3. **Para Codex e Gemini:** o servidor do Habblaud rodando. Se estiver desligado, o notch tenta ligá-lo. Sem ele você continua vendo o Claude.

Teste rápido: se o escritório do Habblaud já mostra o seu uso, o notch também vai mostrar.

### Ainda não tem o Habblaud? Instale primeiro (5 minutos)

O [Habblaud](https://github.com/marmottajr/habblaud) é criado por marmottajr (MIT). Use [este fork](https://github.com/carlosferreirareis/habblaud) para tudo combinar com o notch; o guia completo está no README do original. O caminho curto, no Windows, sem Docker:

1. Instale o **[Claude Code](https://code.claude.com)** (versão 2.1.287 ou mais nova), o **[Node.js](https://nodejs.org) 22.12 ou mais novo** e o **[Git](https://git-scm.com/download/win)**.
2. No PowerShell, na pasta `Tools` do seu usuário (é onde o notch procura por padrão):

```powershell
mkdir $env:USERPROFILE\Tools -Force; cd $env:USERPROFILE\Tools
git clone https://github.com/carlosferreirareis/habblaud.git
cd habblaud
npm install
npm run mod:install
npm run build
npm start
```

3. Abra **http://localhost:4747** para ver o Habblaud funcionando, abra o Claude Code em qualquer projeto e **depois** instale o notch (comando lá em cima).

Se instalou o Habblaud em outra pasta, defina `HABBLAUD_DIR` (veja *Configurações*). O Habblaud suporta Windows 10/11 oficialmente (o README dele lista). O notch foi feito e testado com o Habblaud 0.11.0; versões mais novas do Habblaud ainda não foram testadas.

## Como usar

| Você quer… | Faça isto |
|---|---|
| Abrir | Clique na barrinha fina da borda da tela |
| Ver detalhes | Passe o mouse num anel |
| Recolher | Clique na setinha, ou espere ~4 segundos |
| Mover | Arraste; solte perto de qualquer borda de qualquer monitor |
| Fechar | Clique direito → *Fechar o notch* |

Ele encaixa na borda mais próxima do monitor onde você soltar e lembra o lugar. Nunca pega o foco do teclado, então clicar nele não tira você do editor.

| Borda de baixo | Borda de cima |
|---|---|
| ![Notch na borda de baixo, cartão do Gemini](docs/notch-bottom.png) | ![Notch na borda de cima, cartão do Codex](docs/notch-top.png) |

## Se algo não funcionar

- **Vejo os anéis, mas estão vazios.** Aquele assistente não tem leitura recente. O Claude preenche enquanto uma sessão do Claude Code trabalha; o Codex, enquanto uma sessão do Codex roda. Nada é inventado: sem dado, fica vazio.
- **Só o Claude aparece; Codex e Gemini estão apagados.** O servidor do Habblaud está desligado. Abra o Habblaud, ou veja o cartão: ele diz "Habblaud desligado".
- **O Claude também está vazio.** O mod do Habblaud para o Claude Code não está instalado. Rode `npm run mod:install` na pasta do Habblaud.
- **Onde ele está?** Procure uma barra escura bem fina no meio da borda direita. Clique nela.
- **Não abriu com o Windows.** Rode o comando de instalação de novo.
- **Um número parece velho.** Valores com mais de 30 minutos ficam apagados. Passada a hora do reset, o cartão diz "renovou" até a próxima leitura.

## Configurações (opcional)

Variáveis de ambiente, se o seu ambiente não for o padrão:

| Variável | Padrão | O que faz |
|---|---|---|
| `HABBLAUD_PORT` | `4747` | Porta do servidor local do Habblaud |
| `HABBLAUD_DIR` | `%USERPROFILE%\Tools\habblaud` | Onde o Habblaud está instalado, para o notch poder ligar o servidor |
| `NOTCH_NO_START` | vazio | Use `1` para o notch nunca ligar o servidor do Habblaud |
| `HABBLAUD_USAGE_DIR` | `%USERPROFILE%\.habblaud\usage` | Onde o mod do Claude grava os arquivos de uso |

## Privacidade

Ele **não lê credenciais** e **não acessa a internet**. O único tráfego de rede é com o seu próprio computador (`127.0.0.1`, o servidor local do Habblaud). O código é um punhado de scripts curtos de PowerShell que dá para ler em poucos minutos.

## Bom saber

- A porcentagem do **Gemini** é uma **estimativa**: a contagem de tokens do próprio Habblaud dividida pelos limites padrão dele. O cartão avisa.
- Só Windows.

## Licença

MIT. Veja [LICENSE](LICENSE).
