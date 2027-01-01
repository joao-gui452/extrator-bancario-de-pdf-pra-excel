let
ProcessarPDF=
if Banco = "Caixa" then fnCaixa(Caminho) else 
if Banco = "Sicoob" then fnSicoob(Caminho) else
if Banco = "Sicredi" then fnSicredi(Caminho) else 
if Banco = "Santander" then fnSantander(Caminho) else
if Banco = "Bradesco" then fnBradesco(Caminho) else 
if Banco = "Itaú um mês" then fnItau(Caminho) else
if Banco = "Itaú consolidado" then fnItauconsolidado(Caminho) else
if Banco = "Itaú mais de um mês" then fnItaumaisdeummes(Caminho) else 
if Banco = "PagSeguro" then fnPagseguro(Caminho) else
if Banco = "Banco do Brasil" then fnBancodobrasil(Caminho) else 
if Banco = "Caixa Histórico" then fnCaixaHistórico(Caminho) else 
if Banco = "Itaú Empresas" then fnItauempresas(Caminho) else 
if Banco = "Banco do Brasil simples" then fnBancodobrasilsimples(Caminho) else 
if Banco = "Banco do Brasil (tipo 2)" then fnBancodobrasiltp2(Caminho) else
if Banco = "Stone" then fnStone(Caminho) else
if Banco = "Santander (tipo 2)" then fnSantandertp2(Caminho) else
if Banco = "Caixa (tipo 2 extrato)" then fnCaixatp2(Caminho) else
if Banco = "Sicoob (tipo 2)" then fnSicootp2(Caminho) else
if Banco = "Nubank (em teste)" then fnNubank(Caminho) else
if Banco = "Caixa Gerenciador" then fnCaixagerenciador(Caminho) else
if Banco = "Sicredi Gerente" then fnGerente(Caminho) else
if Banco = "Banco do Brasil aplicação" then fnBancodobrasilaplicacao(Caminho) else
if Banco = "Cresol" then fnCresol(Caminho) else
if Banco = "Cresol Consolidado" then fnCresolconsolidado(Caminho) else
if Banco = "Bradesco Simplificado" then fnBradescosimplificado(Caminho) else "erro",
    #"Erros Removidos" = Table.RemoveRowsWithErrors(ProcessarPDF, {"Valor"}),
    #"Linhas Filtradas" = Table.SelectRows(#"Erros Removidos", each ([Data] <> null))
in
    #"Linhas Filtradas"
