(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each [Personalizado] = 0),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Data Expandida", "Verificação", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "Últimos lançamentos",Comparer.OrdinalIgnoreCase) otherwise false),

    resultado = List.AnyTrue(verificacao)
in
    if resultado = true then 1 else null),
    #"Preenchido Abaixo1" = Table.FillDown(#"Personalização Adicionada4",{"Verificação"}),
    #"Linhas Filtradas4" = Table.SelectRows(#"Preenchido Abaixo1", each ([Verificação] = null)),
    #"Personalização Adicionada3" = Table.AddColumn(#"Linhas Filtradas4", "Personalizar", 
    each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    colunaEncontrada = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            ehTexto = Value.Is(valorCelula, type text)
        in
            ehTexto and Text.Contains(valorCelula, ",")
    )
in
    if List.Count(colunaEncontrada) > 0 then Record.Field(_, colunaEncontrada{0}) else null),
    #"Colunas Removidas" = Table.RemoveColumns(#"Personalização Adicionada3",{"Personalizado", "Id", "Name", "Kind"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas", "Personalizar.1", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> "" and valorComoTexto <> "Crédito" and valorComoTexto <> "Débito" and valorComoTexto <> "Entrada" and valorComoTexto <> "Saída"), // NULL, vazio, crédito ou débito
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Personalização Adicionada",{{"Column1", type date}}),
    #"Erros Substituídos" = Table.ReplaceErrorValues(#"Tipo Alterado3", {{"Column1", null}}),
    #"Preenchido Abaixo" = Table.FillDown(#"Erros Substituídos",{"Column1"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Preenchido Abaixo",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos", each ([Column1] <> null)),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas1",{"Column2", "Column3","Verificação", "Column7"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas1",{"Column1", "Personalizar.1", "Column4", "Column5", "Column6", "Personalizar"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Colunas Reordenadas",{"Column4", "Column5", "Column6"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Removidas2", each ([Personalizar] <> null)),
    #"Linhas Filtradas3" = Table.SelectRows(#"Linhas Filtradas2", each not Text.Contains([Personalizar.1], "saldo",Comparer.OrdinalIgnoreCase)),
    #"Valor Substituído" = Table.ReplaceValue(#"Linhas Filtradas3","#(lf)","",Replacer.ReplaceText,{"Personalizar.1"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Valor Substituído",{{"Personalizar", Currency.Type}}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Tipo Alterado1", "Personalizar.2", each if [Personalizar] >=0 then [Personalizar] else null),
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada1", "Personalizar.3", each if [Personalizar] <= 0 then Number.Abs([Personalizar]) else null),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Personalização Adicionada2",{{"Personalizar.3", Currency.Type}}),
    #"Colunas Reordenadas1" = Table.ReorderColumns(#"Tipo Alterado2",{"Column1", "Personalizar.1", "Personalizar.2", "Personalizar.3", "Personalizar"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Reordenadas1",{{"Personalizar.3", "Débito"}, {"Personalizar.2", "Crédito"}, {"Personalizar", "Valor"}, {"Personalizar.1", "Lançamentos"}, {"Column1", "Data"}})
in
    #"Colunas Renomeadas"
