<p align="center"><img src="media/capa.png" alt="It's Probably Zombies" width="100%"></p>

<h3 align="center">Atenção, sobrevivente: aquilo gemendo atrás de você provavelmente não é o vizinho.</h3>

<p align="center">
<a href="https://ericfr1tzenvalle.github.io/its-probably-zombies/"><b>JOGAR AGORA NO NAVEGADOR</b></a><br>
Celular deitado ou computador · em desenvolvimento
</p>

---

## Sobre o jogo

Parabéns! Você sobreviveu ao fim do mundo. Infelizmente, isso foi a parte fácil.

**It's Probably Zombies** é um tiro em primeira pessoa de ondas, em pixel art com cara de desenho. Sobreviva, junte grana, abra novas áreas, ligue a energia e tente a sorte na caixa de armas. Quando parecer que você pegou o jeito, um evento muda as regras.

<p align="center"><img src="media/principal.png" alt="Combate na Base" width="100%"></p>

## O que te espera

- **12 armas**, da pistola ao plasma, com raridades e elementos
- **16 tipos de zumbi**, além de chefão
- **8 áreas** para destravar, do Pátio à Base
- **16 eventos** que viram a partida: Matilha, Chão de Gelo, Bombardeio, Tudo ou Nada...
- **Máquinas e apostas**, porque o apocalipse não acabou com o seu otimismo
- **25 conquistas**
- **Feito para o celular**, com ajuda na mira e tiro automático

## Imagens

| Salão | Usina |
|:---:|:---:|
| ![Salão](media/salao.png) | ![Usina](media/usina.png) |

| Mata | Cripta |
|:---:|:---:|
| ![Mata](media/mata.png) | ![Cripta](media/cripta.png) |

| Laboratório | Base |
|:---:|:---:|
| ![Laboratório](media/laboratorio.png) | ![Base](media/base.png) |

## Conheça a vizinhança

| Zumbi | Cuidado com |
|---|---|
| **Vira-lata** | Corre, pula e uiva chamando o bando |
| **Catador** | Investida com o carrinho e garrafada |
| **Garçom** | Bandeja que vai e volta, e vira escudo |
| **DJ** | Onda de grave, discos e galera acelerada |
| **Soldador** | Fogo, faíscas e máscara que protege a cabeça |
| **Borracheiro** | Pneu rolando. Pule |
| **Guindaste** | Te puxa com o ímã. Depois disso, é a sua chance |

## Controles

| Ação | Celular | Computador |
|---|---|---|
| Andar | Direcional | WASD |
| Mirar e atirar | Arrastar e botão de tiro | Mouse |
| Pular | Botão | Espaço |
| Trocar de arma | Botão | Q |
| Granada | Botão | G |
| Recarregar | Automático | R |
| Usar máquina ou porta | Botão na tela | E |
| Pausa | Botão | Esc |

## Em breve

- **Cooperativo** com sala por código
- Mais zumbis

---

## Para desenvolvedores

Feito em **Godot 4.5**. Abra `project.godot` e aperte F5.

| Pasta | O que tem |
|---|---|
| `scripts/` | Regras (`jogo.gd`), zumbis novos (`novos.gd`), HUD e menus |
| `cenas/` | Jogo e mapa |
| `shaders/` | Luz, contorno, céu e paleta de 33 cores |
| `fontes/` | Folhas de zumbi e texturas em PNG |
| `dados/` | Números de armas, inimigos, portas e colisão |
| `docs/` | Versão web publicada no GitHub Pages |

Depois de trocar uma imagem em `fontes/`:

```
godot --headless --path . --script res://ferramentas/monta.gd
```

## Créditos

**Autor:** [ericfr1tzenvalle](https://github.com/ericfr1tzenvalle)

Modelos, texturas, efeitos, músicas e sons de terceiros são CC0 (Kenney, KayKit, Quaternius, ambientCG, OpenGameArt e Free Firearm Sound Library). Fonte Jersey 10, licença OFL. Motor [Godot](https://godotengine.org), licença MIT.
