(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each [Personalizado] = 0),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind"}),
    #"Valor Substituído3" = Table.ReplaceValue(#"Colunas Removidas","[image]","",Replacer.ReplaceText,{"Column3","Column4"}),
    #"Valor Substituído4" = Table.ReplaceValue(#"Valor Substituído3","",null,Replacer.ReplaceValue,{"Column3","Column4"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Valor Substituído4", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""), // Auto explicativo
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),


    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Personalizar.1", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            ehTexto = Value.Is(valorCelula, type text)
        in
            ehTexto and Text.Contains(valorCelula, ",")
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Linhas Filtradas1" = Table.SelectRows(#"Personalização Adicionada1", each not Text.Contains([Personalizar], "saldo", Comparer.OrdinalIgnoreCase)),
    #"Índice Adicionado" = Table.AddIndexColumn(#"Linhas Filtradas1", "Índice", 0, 1, Int64.Type),
    #"Índice Adicionado1" = Table.AddIndexColumn(#"Índice Adicionado", "Índice.1", 1, 1, Int64.Type),
    #"Consultas Mescladas" = Table.NestedJoin(#"Índice Adicionado1", {"Índice.1"}, #"Índice Adicionado1", {"Índice"}, "Índice Adicionado1", JoinKind.LeftOuter),
    #"Índice Adicionado1 Expandido" = Table.ExpandTableColumn(#"Consultas Mescladas", "Índice Adicionado1", {"Personalizar", "Personalizar.1"}, {"Personalizar.2", "Personalizar.1.1"}),
    #"Personalização Adicionada6" = Table.AddColumn(#"Índice Adicionado1 Expandido", "Personalizar.4", each if [Personalizar.1] <> null and [Personalizar.1.1] = null then [Personalizar] & " - " & [Personalizar.2] else [Personalizar]),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada6",{"Índice", "Índice.1", "Personalizar.2", "Personalizar.1.1", "Personalizar"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas3",{{"Personalizar.4", "Personalizar"}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Colunas Renomeadas1", "Personalizar.2", each if [Personalizar.1] = null then null else if Text.EndsWith ([Personalizar.1], "C") then [Personalizar.1] else null),
    #"Personalização Adicionada3" = Table.AddColumn(#"Personalização Adicionada2", "Personalizar.3", each if [Personalizar.1] = null then null else if Text.EndsWith([Personalizar.1], "D") then [Personalizar.1] else null),
    #"Preenchido Abaixo" = Table.FillDown(#"Personalização Adicionada3",{"Column1"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Preenchido Abaixo",{"Column2", "Column3", "Column4", "Column5", "Column6", "Personalizado", "Column7", "Column8"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas1",{"Column1", "Personalizar", "Personalizar.2", "Personalizar.3", "Personalizar.1"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Reordenadas",{ {"Personalizar.3", "Débito"}, {"Personalizar.2", "Crédito"}, {"Personalizar", "Lançamentos"}, {"Column1", "Data"}}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Renomeadas", each ([Personalizar.1] <> null)),
    #"Valor Substituído" = Table.ReplaceValue(#"Linhas Filtradas2","#(lf)","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Valor Substituído1" = Table.ReplaceValue(#"Valor Substituído","C","",Replacer.ReplaceText,{"Crédito"}),
    #"Valor Substituído2" = Table.ReplaceValue(#"Valor Substituído1","D","",Replacer.ReplaceText,{"Débito"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Valor Substituído2",{{"Data", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Data"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Erros Removidos",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Tipo Alterado1", "Valor", each if Text.EndsWith([Personalizar.1], "D") then -[Débito] else if Text.EndsWith([Personalizar.1], "C") then [Crédito] else null),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada4",{"Personalizar.1"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Colunas Removidas2", each ([Lançamentos] <> "[image]"))
in
    #"Linhas Filtradas3"
