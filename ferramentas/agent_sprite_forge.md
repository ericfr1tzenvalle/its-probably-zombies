# Agent Sprite Forge — fluxo auxiliar de personagens

Projeto externo: [0x0funky/agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge), licença MIT. Versão de referência baixada para o workspace: [`a5c0bc4b8891eda9af8540d3e094da38db07e8fa`](https://github.com/0x0funky/agent-sprite-forge/tree/a5c0bc4b8891eda9af8540d3e094da38db07e8fa).

A ferramenta fica separada do repositório do jogo; não é dependência de runtime nem foi incluída na exportação web. O clone do workspace contém `skills/`, `docs/`, e os metadados do plugin. Não é necessário instalar globalmente para consultar os guias neste workspace. A instalação permanente no Codex local é opcional e está descrita no [guia oficial do projeto](https://github.com/0x0funky/agent-sprite-forge/blob/a5c0bc4b8891eda9af8540d3e094da38db07e8fa/docs/tools.md).

## Fluxo para os zumbis de It's Probably Zombies

- `generate2dsprite`: aprovar um master do personagem e manter roupa, traço, proporções, paleta e acessórios em todas as ações. Usar guias de poses, registro dos pés e escala, recorte/QA, e exportação para Godot.
- `video2dsprite`: quando for vantajoso, registrar frames de um clipe em uma tela fixa, escolher ciclos, limpar o fundo e exportar; o clipe deve ser revisto antes da aceitação.
- Para as oito direções do nosso FPS, usar o master aprovado em cada direção sob a mesma altura e enquadramento, e revisar alternância de pernas e continuidade de objetos. O guia eight-ways nativo é voltado principalmente a mapas vistos de cima; adaptar o enquadramento à câmera do jogo, sem copiar o ângulo.
- A arte do jogo continua sendo cartoon 2D em alta resolução sem dither embutido; o filtro pixelado continua no Godot. Não trocar esse estilo por um acabamento pixelado automaticamente.
- Manter a folha no contrato de sprites do jogo; fazer QA por ação/direção antes de importar. Não alterar colisão nem lógica de combate a partir da arte.

As skills do projeto são `generate2dsprite`, `video2dsprite`, `generate2dmap`, `generate2dmedia` e `codeart2d`. Dependências Python numpy, Pillow e scipy e ffmpeg estão disponíveis no workspace de referência. A geração e exportação de um personagem real ainda não foram testadas com esse toolkit; avaliar primeiro sobre um master do jogo aprovado.
