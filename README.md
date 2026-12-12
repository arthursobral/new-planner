# Planner

Planner pessoal de team lead: tickets, equipe e reuniões. É um arquivo HTML só, sem instalação, servidor ou banco de dados. Nada sai do computador.

## Usar

1. Baixe esta pasta e guarde num lugar fixo, como `Documentos\Planner`.
2. Dê dois cliques em `Criar atalho.cmd`. Ele cria o atalho **Planner** na Área de Trabalho e no menu Iniciar, que abre em janela própria no Edge ou no Chrome. O planner abre e fecha uma vez durante o processo, para ajustar o ícone da barra de tarefas.
3. No planner, clique em **Começar do zero** e depois em **Salvar em arquivo JSON**. A partir daí, cada mudança é gravada sozinha nesse arquivo.

Ao reabrir, o navegador pode pedir permissão para usar o arquivo. Se houver a opção de permitir em todas as visitas, escolha essa.

### Se a empresa bloquear o `.cmd`

Clique com o botão direito na Área de Trabalho, em **Novo > Atalho**, e cole, ajustando o caminho:

```
"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --app="file:///C:/Users/SEU_USUARIO/Documents/Planner/index.html"
```

Depois, em **Propriedades > Alterar ícone**, escolha o `xicara.ico`.

## Atualizar

Baixe uma cópia dos dados por garantia e troque só o `index.html`, na mesma pasta.

## Desenvolver

Edite o `index.html` e recarregue. Para rodar a conferência, abra `index.html#teste`: o título da página mostra `TESTE OK`.

Os dados (`*.json`) ficam fora do repositório de propósito.
