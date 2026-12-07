# Habblaud Notch

[English](README.md) · **Português**

Um notch pequeno, sempre no topo, para Windows, que mantém o uso dos seus planos do **Claude, Codex e Gemini** na tela, sem precisar abrir o escritório do [Habblaud](https://github.com/marmottajr/habblaud).

- Dois anéis por assistente: **interno = sessão de 5 horas, externo = semana**. Sem números nos anéis; a cor vai de verde a amarelo e vermelho.
- Passe o mouse num anel e um cartão mostra os detalhes: quanto já usou e quando renova.
- Fica numa borda da tela como uma barrinha fina. **Clique na barra para abrir.** Ele recolhe sozinho em uns 4 segundos (ou use a setinha).
- **Arraste** para qualquer borda de qualquer monitor. Ele encaixa na borda mais próxima e lembra onde você deixou.
- Nunca pega o foco do teclado, então clicar nele não tira você do editor ou do terminal.

> Complemento não oficial. Sem ligação com o Habblaud. Ele só lê o que o Habblaud já coleta no seu computador.

## Privacidade

Ele **não lê credenciais** e **não acessa a internet**. O único tráfego de rede é com o seu próprio computador (`127.0.0.1`, o servidor local do Habblaud). Dá para ler o código: são quatro scripts curtos.

## Requisitos

- Windows 10 ou 11 (usa o Windows PowerShell 5.1 que já vem no sistema; não instala nada).
- Habblaud com o **mod do Claude Code** instalado (é ele que registra o uso do Claude). Testado com o Habblaud 0.11.0.
- Para **Codex e Gemini**: o servidor do Habblaud precisa estar rodando. Se não estiver, o notch tenta iniciá-lo (veja abaixo). Sem ele você continua vendo o Claude.

## Instalação

```powershell
git clone https://github.com/carlosferreirareis/habblaud-notch.git
cd habblaud-notch
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Isso cria um atalho na pasta de inicialização (abre ao entrar no Windows, sem janela de console) e abre o notch agora. Para remover: `powershell -ExecutionPolicy Bypass -File .\uninstall.ps1` (use `-RemoveSettings` para esquecer a posição salva).

## Como usar

| Você quer… | Faça isto |
|---|---|
| Abrir | Clique na barrinha da borda da tela |
| Ver detalhes | Passe o mouse num anel |
| Recolher | Clique na setinha, ou espere ~4 s |
| Mover | Arraste; solte perto de qualquer borda de qualquer monitor |
| Fechar | Clique direito → *Fechar o notch* |

## Configurações (variáveis de ambiente)

| Variável | Padrão | O que faz |
|---|---|---|
| `HABBLAUD_PORT` | `4747` | Porta do servidor local do Habblaud |
| `HABBLAUD_DIR` | `%USERPROFILE%\Tools\habblaud` | Onde o Habblaud está instalado, para o notch poder iniciar o servidor |
| `NOTCH_NO_START` | vazio | Use `1` para o notch nunca iniciar o servidor do Habblaud |
| `HABBLAUD_USAGE_DIR` | `%USERPROFILE%\.habblaud\usage` | Onde o mod do Claude grava os arquivos de uso |

## Bom saber

- Os números do Claude só se mexem enquanto uma sessão do Claude Code trabalha, porque é nesse momento que o mod registra. Valor com mais de 30 minutos aparece apagado como desatualizado; passada a hora do reset aparece "renovou", nunca um 0% inventado.
- O **Codex** só tem números enquanto uma sessão do Codex está rodando. Até lá os anéis ficam vazios.
- A porcentagem do **Gemini** é uma **estimativa**: a contagem de tokens do próprio Habblaud dividida pelos limites padrão dele.
- Só Windows.

## Licença

MIT. Veja [LICENSE](LICENSE).
