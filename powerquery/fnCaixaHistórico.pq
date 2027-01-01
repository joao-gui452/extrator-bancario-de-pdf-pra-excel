(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each [Personalizado] = 0),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado", "Column2", "Column3"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each let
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
    #"Linhas Filtradas4" = Table.SelectRows(#"Linhas Filtradas1", each not Text.Contains([Personalizar], "consulta realizada", Comparer.OrdinalIgnoreCase)),
    #"Linhas Filtradas5" = Table.SelectRows(#"Linhas Filtradas4", each not Text.Contains([Personalizar], "página", Comparer.OrdinalIgnoreCase)),
    #"Índice Adicionado" = Table.AddIndexColumn(#"Linhas Filtradas5", "Índice", 0, 1, Int64.Type),
    #"Índice Adicionado1" = Table.AddIndexColumn(#"Índice Adicionado", "Índice.1", 1, 1, Int64.Type),
    #"Consultas Mescladas" = Table.NestedJoin(#"Índice Adicionado1", {"Índice"}, #"Índice Adicionado1", {"Índice.1"}, "Índice Adicionado1", JoinKind.LeftOuter),
    #"Índice Adicionado1 Expandido" = Table.ExpandTableColumn(#"Consultas Mescladas", "Índice Adicionado1", {"Personalizar"}, {"Índice Adicionado1.Personalizar"}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Índice Adicionado1 Expandido", "Personalizar.2", each if [Personalizar.1] = null then null else if Text.EndsWith ([Personalizar.1], "C") then [Personalizar.1] else null),
    #"Personalização Adicionada3" = Table.AddColumn(#"Personalização Adicionada2", "Personalizar.3", each if [Personalizar.1] = null then null else if Text.EndsWith([Personalizar.1], "D") then [Personalizar.1] else null),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Personalização Adicionada3",{ {"Personalizar.3", "Débito"}, {"Personalizar.2", "Crédito"}, {"Personalizar", "Lançamentos"}, {"Column1", "Data"}}),
    #"Valor Substituído1" = Table.ReplaceValue(#"Colunas Renomeadas","C","",Replacer.ReplaceText,{"Crédito"}),
    #"Valor Substituído2" = Table.ReplaceValue(#"Valor Substituído1","D","",Replacer.ReplaceText,{"Débito"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Valor Substituído2",{{"Data", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Data"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Erros Removidos",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Tipo Alterado1", "Valor", each if [Crédito] <> null then [Crédito] else if [Débito] <> null then -[Débito] else null),
    #"Personalização Adicionada5" = Table.AddColumn(#"Personalização Adicionada4", "Personalizar", each if [Valor] <> null then null else [Índice Adicionado1.Personalizar] & " - " & [Lançamentos]),
    #"Consultas Mescladas1" = Table.NestedJoin(#"Personalização Adicionada5", {"Índice.1"}, #"Personalização Adicionada5", {"Índice"}, "Personalização Adicionada5", JoinKind.LeftOuter),
    #"Personalização Adicionada5 Expandido" = Table.ExpandTableColumn(#"Consultas Mescladas1", "Personalização Adicionada5", {"Personalizar"}, {"Personalização Adicionada5.Personalizar"}),
    #"Personalização Adicionada6" = Table.AddColumn(#"Personalização Adicionada5 Expandido", "lançamento", each if [Personalização Adicionada5.Personalizar] = null then [Lançamentos] else [Personalização Adicionada5.Personalizar]),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada6",{"Personalizar.1", "Column4", "Column5", "Column6", "Column8", "Column7", "Lançamentos", "Índice", "Índice.1", "Índice Adicionado1.Personalizar", "Personalizar", "Personalização Adicionada5.Personalizar"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas2",{"Data", "lançamento", "Crédito", "Débito", "Valor"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Reordenadas",{{"lançamento", "lançamentos"}}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Renomeadas1", each ([Data] <> null))
in
    #"Linhas Filtradas2"
