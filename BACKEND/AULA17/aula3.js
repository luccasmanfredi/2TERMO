// Importa como "dados" a função exportada pelo arquivo "aula01.js". 
const { carregarDados } = require("./aula1");

// A função exibe um relatório com:
function gerarRelatorioStatus (maquinas) {
    console.log("=== RELATORIO DO SUPERVISOR ===");

     // Quantidade de máquinas através de "maquinas.length"
    console.log(`Total de maquinas cadastradas: ${maquinas.length}`);

    // Aplicação de filtro por status.
    // Quantidade de máquinas em manutenção retornadas através do filro de status "em manutencao";
    const emManutencao = maquinas.filter((m) => m.status === "manutencao");
    console.log(`Maquinas em manutencao (${emManutencao.length})`);
    // O forEach percorre essas máquinas com o estado "emManutencao" e exibe "id" e "nome".

    emManutencao.forEach((m) => console.log (` - ID ${m.id}: ${m.nome}`));

    // Aplicação de filtro por setor.
    const setorUsinagem = maquinas.filter((m) => m.setor === 'Usinagem');
    console.log(`Maquinas no setor de Usinagem: ${setorUsinagem.length}`);
}

// Teste
const lista = carregarDados();
// Gera o relatório através da lista definida por "maquinas.json"
gerarRelatorioStatus(lista)