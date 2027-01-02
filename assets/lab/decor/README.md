# Decoração modular do laboratório — folhas 01–04

As quatro folhas originais de arte ficam em `fontes/laboratorio_decor/folhas/` (não exportadas pelo Godot). Os PNGs RGBA recortados, malhas de relevo OBJ e cenas reutilizáveis ficam aqui. Sem filtro retrô na pintura: o jogo continuará aplicando seu filtro global.

## Como usar

1. Abra `assets/lab/decor/catalogo.tscn` e rode a cena atual (F6) para visualizar as 24 peças.
2. Arraste uma cena de `cenas/` para uma sala no editor, ou instancie na sala procedural. O pivô fica no centro da peça, na parede; o lado pintado aponta para **+Z local**. Dimensões em metros estão nos metadados da raiz de cada cena.
3. A sala redonda em `scripts/laboratorio.gd` é criada por script. Use o auxiliar `LabDecor.parede` com ela (exemplo para colocar futuramente no fim de `_objetos()`):

   ```gdscript
   LabDecor.parede(sala, "grelha_ventilacao", 45.0, H + 1.5, R)
   ```

   O primeiro valor numérico é o ângulo em graus no sistema de coordenadas local do laboratório, o segundo é a altura central e o terceiro é o raio da parede. O auxiliar orienta a peça para dentro e recua a face conforme sua largura, evitando que as bordas entrem na parede curva.

Para placas e dutos voltados para baixo, há também o auxiliar:

   ```gdscript
   LabDecor.teto(sala, "exaustor_circular", 4.0, 2.5, TETO, 90.0)
   ```

   O pivô fica junto à superfície, e +Z local aponta para baixo. A luminária foi desenhada de perfil e serve de relevo de parede ou referência para um prop suspenso volumétrico; não é uma luminária 3D cilíndrica nem possui luz ou animação própria. O exaustor também é estático neste lote.

As posições do cenário publicado **não foram modificadas** neste lote. As peças são decorativas, **sem colisão**, e a pintura e as laterais estão separadas para facilitar alterações de material. As cenas usam material unshaded com recorte alfa para preservar a arte no catálogo; ao integrá-las visualmente ao mapa, o shader de iluminação personalizado do jogo ainda deverá ser conectado, especialmente durante o estado sem energia. Para uso em grande quantidade, agrupar as instâncias estáticas por atlas/material e medir no perfil móvel.

## Conteúdo

| Folha | Peça | Tipo | Triângulos |
|---|---|---|---:|
| 01 | `grelha_ventilacao` | plano | 2 |
| 01 | `caixa_eletrica` | relevo raso | 158 |
| 01 | `tubo_u_valvula` | relevo raso | 146 |
| 01 | `painel_analogico` | relevo raso | 30 |
| 01 | `cabos_curvos` | relevo raso | 102 |
| 01 | `placa_perigo` | plano | 2 |
| 02 | `tubo_vertical` | relevo raso | 60 |
| 02 | `tubo_horizontal` | relevo raso | 60 |
| 02 | `coto_90` | relevo raso | 92 |
| 02 | `juncao_t` | relevo raso | 90 |
| 02 | `tubo_registro` | relevo raso | 158 |
| 02 | `tubos_manometro` | relevo raso | 90 |
| 03 | `exaustor_circular` | relevo raso | 26 |
| 03 | `duto_reto` | relevo raso | 80 |
| 03 | `duto_cotovelo` | relevo raso | 60 |
| 03 | `luminaria_suspensa` | relevo raso | 94 |
| 03 | `eletrocalha` | relevo raso | 94 |
| 03 | `suporte_x` | relevo raso | 94 |
| 04 | `monitor_crt` | relevo raso | 50 |
| 04 | `terminal_acesso` | relevo raso | 64 |
| 04 | `placa_biorrisco` | plano | 2 |
| 04 | `placa_saida` | plano | 2 |
| 04 | `suporte_amostras` | relevo raso | 140 |
| 04 | `medidor_cientifico` | relevo raso | 34 |
| | **Total** | | **1730** |

Os monitores, terminal, amostras e medidor têm indicadores pintados, sem mecânica interativa ou estado de energia nesta folha. As duas placas de sinalização são decalques planos; devem ser posicionadas conforme as rotas reais do jogo.

Os tubos são módulos de parede com profundidade visual, não canos cilíndricos completos ou props independentes para serem vistos por trás. Ajuste o encontro de flanges e a escala de acordo com a montagem.

## Regeneração e validação

As cenas estão em TSCN formato 3 e as laterais em OBJ, sem depender do formato novo de ArrayMesh. Para regenerar após editar os PNGs recortados:

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://ferramentas/gera_decor_lab.gd
godot --headless --editor --path . --import
godot --headless --path . --script res://ferramentas/testa_decor_lab.gd
```

A contagem inclui a face de 2 triângulos e a lateral simplificada, sem paredes e câmera de amostra. Validação local de carregamento e contagem executada em Godot 4.8; alvo do projeto permanece Godot 4.5. O desempenho no navegador e o acabamento sob a iluminação do laboratório ainda precisam de teste in-game na integração.
