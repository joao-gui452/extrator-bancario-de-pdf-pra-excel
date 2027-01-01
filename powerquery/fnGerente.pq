(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16"}),
        #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind", "Column2"}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Colunas Removidas", "Personalizado", each let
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
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null // Garante que não seja data
        in
            naoEhNuloOuVazio and contemLetra and naoEhData
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada3",{"Column3"}),
    #"Colunas Renomeadas2" = Table.RenameColumns(#"Colunas Removidas3",{{"Personalizado", "Column3"}}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Renomeadas2",{"Column1", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16"}),
    AddIndex = Table.AddIndexColumn(#"Colunas Reordenadas", "idx", 0, 1),

    // Agora Data e Lançamento ficam fixas — só Débito/Crédito sofrem unpivot
    Unpivot = Table.UnpivotOtherColumns(AddIndex, {"idx", "Column1", "Column3"}, "NomeColuna", "Valor"),

    AddTipo = Table.AddColumn(Unpivot, "Tipo", each
        if Text.Lower(Text.Trim([Valor])) = "débito" or Text.Lower(Text.Trim([Valor])) = "debito"
        then "Débito"
        else if Text.Lower(Text.Trim([Valor])) = "crédito" or Text.Lower(Text.Trim([Valor])) = "credito"
        then "Crédito"
        else null
    ),

    Ordenado = Table.Sort(AddTipo,{{"NomeColuna", Order.Ascending}, {"idx", Order.Ascending}}),

    FillDown = Table.FillDown(Ordenado, {"Tipo"}),

    SemCabecalho = Table.SelectRows(FillDown, each
        [Tipo] <> null and
        Text.Lower(Text.Trim([Valor])) <> "débito" and
        Text.Lower(Text.Trim([Valor])) <> "debito" and
        Text.Lower(Text.Trim([Valor])) <> "crédito" and
        Text.Lower(Text.Trim([Valor])) <> "credito" and
        [Valor] <> null and
        Text.Trim([Valor]) <> "" and
        Text.Lower(Text.Trim([Valor])) <> "null"
    ),

    OrdemOriginal = Table.Sort(SemCabecalho, {{"idx", Order.Ascending}}),

#"Linhas Filtradas1" = Table.SelectRows(OrdemOriginal, each Text.Contains([Valor], ",")),
    #"Linhas Classificadas" = Table.Sort(#"Linhas Filtradas1", {{"idx", Order.Ascending},
    {each Number.From(Text.AfterDelimiter([NomeColuna], "Column")), Order.Ascending}
    
}),
    Final = Table.SelectColumns(#"Linhas Classificadas", {"Column1", "Column3", "Valor", "Tipo", "idx"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(Final,{{"Valor", Currency.Type}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Valor"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Erros Removidos", each not Text.Contains([Column3], "saldo", Comparer.OrdinalIgnoreCase)),
    #"Linhas Filtradas3" = Table.SelectRows(#"Linhas Filtradas2", each not Text.Contains([Column3], "S A L D O", Comparer.OrdinalIgnoreCase)),
    #"Personalização Adicionada" = Table.AddColumn(#"Linhas Filtradas3", "Débito", each if [Tipo] = "Débito" then -[Valor] else null),
    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Crédito", each if [Tipo] = "Crédito" then [Valor] else null),
    // Após o OrdemOriginal, antes do Final:
    SemDuplicados = Table.Distinct(#"Personalização Adicionada1", {"idx"}),
    #"Colunas Removidas1" = Table.RemoveColumns(SemDuplicados,{"Tipo", "idx"}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Colunas Removidas1", "Personalizar", each if [Débito] <> null then [Débito] else [Crédito]),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada2",{"Valor"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas2",{{"Personalizar", "Valor"}}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Renomeadas1",{{"Column1", "Data"}, {"Column3", "Lançamentos"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Data", type date}}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Data"})


in
    #"Erros Removidos1"
