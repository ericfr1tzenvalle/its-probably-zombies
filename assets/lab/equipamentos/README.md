# Equipamentos principais — lote 05

Quatro modelos tridimensionais low-poly, inspirados na folha aprovada em
`fontes/laboratorio_decor/folhas/05_equipamentos_principais.webp`. Contornos
preto-arroxeados, metal verde, cobre e ferrugem em blocos, sem filtro embutido.
A modelagem é uma interpretação volumétrica da concept art, não uma projeção plana.

| Modelo | Uso | Movimento ambiental |
| --- | --- | --- |
| capsula_inteira | substituir os cinco tanques vivos | bolhas e superfície do líquido; LEDs |
| capsula_quebrada | substituir o tanque vazio | gota de vazamento e LEDs |
| computador_cientifico | substituir computadores antigos | onda CRT luminosa, botões e medidores |
| reator_central | substituir reator sob o portal | núcleo com rotor, bolhas e indicadores |

## Visualização e instalação

Abra `preview.tscn` e rode a cena (F6). Teclas **1–4** escolhem o modelo;
**E** alterna energia. As cenas em `cenas/` instanciam os GLB e o animador.
Os GLB também podem ser importados individualmente. A frente é +Z em Godot;
as origens ficam no chão. Os objetos móveis têm nomes estáveis.
Chame `equipamento.liga(energia)` ao mudar o estado. As animações pausam
quando a instância está invisível ou a mais de 28 m da câmera. Cápsulas
mantêm bolhas residuais mesmo no escuro. Sem OmniLight3D criadas por prop.

## Integração no mapa (ainda não aplicada)

- Preservar a geometria das escadas, corredores, hitboxes e navegação.
- Cápsulas: base de aproximadamente 1,9 m de diâmetro, altura 2,9 m;
  verificar extensão das tubulações e dos pés antes de ajustar a colisão.
  Manter zumbis existentes como sprites, dentro do cilindro translúcido.
- Computadores: cerca de 1,8 m de largura e 2,1 m de altura.
  Girar a frente para o interior da sala e conferir o espaço de circulação.
- Reator central: diâmetro aproximado de 4,9 m e 3,25 m de altura.
  Verificar o espaço sob a passarela (H=3,6) e preserve o portal de cima.
- **Luzes:** usar as listas de luzes do shader do jogo, intensidade discreta
  (0,10–0,25, raios de 2–4 m), verde nas cápsulas, ciano suave no reator
  e amarelo/ciano no console. Agrupar luzes próximas e não exceder as seis
  luzes simultâneas já previstas pelo renderizador. Desligar quando a energia
  acabar, mantendo só um brilho residual nos tanques.
- Atenção: na integração atual do main, `LabEnfeites.LUZES` são adicionadas
  antes da limpeza de luzes antigas em `Lab.solidos`. Mover a inclusão para
  depois dessa limpeza para as luzes locais não desaparecerem.
- O preview usa iluminação padrão do Godot. O mapa usa shader próprio de luz
  e filtro, portanto testar as cores, transparência do vidro, desenhos do
  personagem atrás dele, e custo real no navegador/mobile antes de substituir
  os modelos existentes. Não aplicar filtro retro na própria textura.

## Recriar e testar
```
blender -b -t 2 --python ferramentas/modela_equipamentos_lab.py -- assets/lab/equipamentos/modelos
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://ferramentas/testa_equipamentos_lab.gd
```
