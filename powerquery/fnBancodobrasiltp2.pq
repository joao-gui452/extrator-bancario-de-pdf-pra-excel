(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column10", "Column11", "Column12", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9"}, {"Column1", "Column10", "Column11", "Column12", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            valorComoTexto = Text.From(valorCelula),
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""),
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false),
            contemLetra = List.AnyTrue(verificacaoLetras),
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null,
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false)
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
    #"Valor Substituído" = Table.ReplaceValue(#"Personalização Adicionada1","S A L D O","saldo",Replacer.ReplaceText,{"Personalizar"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Valor Substituído", each not Text.Contains([Personalizar], "saldo", Comparer.OrdinalIgnoreCase)),
    #"Linhas Filtradas2" = Table.SelectRows(#"Linhas Filtradas1", each ([Personalizar.1] <> null)),
    #"Dividir Coluna por Delimitador" = Table.SplitColumn(#"Linhas Filtradas2", "Personalizar.1", Splitter.SplitTextByDelimiter(" ", QuoteStyle.Csv), {"Personalizar.1.1", "Personalizar.1.2"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Dividir Coluna por Delimitador",{{"Column1", "Data"}}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Colunas Renomeadas1",{{"Data", type date}}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Tipo Alterado",{{"Personalizar.1.1", Currency.Type}}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Tipo Alterado2", "Personalizar.1", each if [Personalizar.1.2] = "(+)" then [Personalizar.1.1] else -[Personalizar.1.1]),
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada4", "Débito", each if [Personalizar.1] < 0 then [Personalizar.1.1] else null),
    #"Personalização Adicionada5" = Table.AddColumn(#"Personalização Adicionada2", "Crédito", each if [Personalizar.1] > 0 then [Personalizar.1.1] else null),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Personalização Adicionada5",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Tipo Alterado1",{"Personalizar.1", "Valor"}),
    #"Colunas Renomeadas2" = Table.RenameColumns(#"Colunas Renomeadas",{{"Personalizar", "Lançamentos"}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Colunas Renomeadas2", {"Data"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Erros Removidos",{"Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Personalizar.1.1", "Personalizar.1.2", "Column10", "Column9", "Column11", "Column12"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas2",{"Data", "Débito", "Crédito", "Valor"})
in
    #"Colunas Reordenadas"
