<p align="center"><img src="media/capa.png" alt="It's Probably Zombies" width="100%"></p>

<h3 align="center">Atenção, sobrevivente: aquilo gemendo atrás de você provavelmente não é o vizinho.</h3>

<p align="center">
<a href="https://ericfr1tzenvalle.github.io/its-probably-zombies/"><b>JOGAR AGORA NO NAVEGADOR</b></a><br>
Celular deitado ou computador · em desenvolvimento
</p>

---

## Sobre o jogo

Parabéns! Você sobreviveu ao fim do mundo. Infelizmente, isso foi a parte fácil.

Em **It's Probably Zombies**, um tiro em primeira pessoa de ondas, sua missão é simples: não morrer. Sua missão secundária também é não morrer, só que com uma arma melhor. Junte grana, abra portas que alguém trancou por um ótimo motivo, ligue a energia sem ler o manual e enfie seu dinheiro numa caixa misteriosa. Pode sair um lança-plasma. Pode sair outra coisa. A gerência não se responsabiliza.

Quando você achar que pegou o jeito, o jogo vai perceber. E vai mudar as regras, porque sua autoestima estava alta demais.

<p align="center"><img src="media/principal.png" alt="Combate na Base" width="100%"></p>

## O que te espera

- **12 armas**, da pistola ao plasma. Todas resolvem problemas. Algumas criam outros.
- **16 tipos de zumbi**, além de chefão. Nenhum deles quer conversar.
- **8 áreas** para destravar, do Pátio à Base. Cada porta custa caro e leva a um lugar pior.
- **16 eventos**: Matilha, Chão de Gelo, Bombardeio, Tudo ou Nada... Alguém está se divertindo, e não é você.
- **Máquinas e apostas**, porque o apocalipse acabou com tudo, menos com o seu péssimo julgamento financeiro.
- **25 conquistas**. Não pagam boleto, mas você vai querer mesmo assim.
- **Feito para o celular**, com ajuda na mira e tiro automático. Ninguém vai saber. Só nós.

## Imagens

| Salão | Usina |
|:---:|:---:|
| ![Salão](media/salao.png) | ![Usina](media/usina.png) |
| Comida vencida, atendimento pior | Energia limpa, clientela nem tanto |

| Mata | Cripta |
|:---:|:---:|
| ![Mata](media/mata.png) | ![Cripta](media/cripta.png) |
| Ar puro e gemidos | Os moradores não aceitam visita |

| Laboratório | Base |
|:---:|:---:|
| ![Laboratório](media/laboratorio.png) | ![Base](media/base.png) |
| A ciência pede desculpas | Se chegou aqui, parabéns. Corra |

## Conheça a vizinhança

| Zumbi | O que ele quer com você |
|---|---|
| **Vira-lata** | Brincar. Com os seus tornozelos. Trouxe amigos |
| **Catador** | Reciclar você. Vem de carrinho e joga garrafa |
| **Garçom** | Servir uma bandejada que vai e volta. A gorjeta é obrigatória |
| **DJ** | Tocar um grave que te arremessa longe. Não aceita pedidos |
| **Soldador** | Te aquecer. Muito. A máscara protege a cabeça dele, não a sua |
| **Borracheiro** | Devolver um pneu. Rolando. Pule |
| **Guindaste** | Um abraço, puxando você com um ímã. Se errar, é a sua chance |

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

- **Cooperativo** com sala por código, para você morrer acompanhado
- Mais zumbis. Ninguém pediu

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
