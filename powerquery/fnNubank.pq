(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Personalizado Adicionado1" = Table.AddColumn(#"Colunas Removidas1", "Personalizado.2", each let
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
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Personalizado Adicionado1",{{"Column1", type date}}),
    #"Erros Substituídos" = Table.ReplaceErrorValues(#"Tipo Alterado1", {{"Column1", null}}),
    #"Preenchido Abaixo1" = Table.FillDown(#"Erros Substituídos",{"Column1"}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Preenchido Abaixo1", "Personalizar", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "Entrada",Comparer.OrdinalIgnoreCase) otherwise false),

    resultado = List.AnyTrue(verificacao),
        verificacao2 = List.Transform(valoresDaLinha, each try Text.Contains(_, "Saída", Comparer.OrdinalIgnoreCase )otherwise false),
    resultado2 = List.AnyTrue(verificacao2)

in
    if resultado = true then 1 else if resultado2 = true then 2 else null ),
    #"Personalização Adicionada" = Table.AddColumn(#"Personalização Adicionada1", "Lançamentos", each if [Column3] = null then [Column2] else [Column3] & " - " & [Column2]),
    #"Personalização Adicionada3" = Table.AddColumn(#"Personalização Adicionada", "Personalizar.1", each if [Personalizar] = 1 then 1 else if [Personalizar] = 2 then 2 else null),
    #"Preenchido Abaixo" = Table.FillDown(#"Personalização Adicionada3",{"Personalizar"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Preenchido Abaixo", each ([Personalizar.1] = null)),
    #"Colunas Removidas" = Table.RemoveColumns(#"Linhas Filtradas1",{"Personalizar.1"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Removidas", each not Text.Contains([Lançamentos], "saldo",Comparer.OrdinalIgnoreCase)),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Linhas Filtradas2",{{"Personalizado.2", Currency.Type}}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Tipo Alterado", "Personalizar.1", each try [Personalizado.2] otherwise [Column4]),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada4",{"Personalizado.2"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Removidas2",{{"Personalizar.1", "Personalizado.2"}}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Personalizado.2", Currency.Type}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Tipo Alterado2", "Valor", each if [Personalizar] = 1 then [Personalizado.2] else -[Personalizado.2]),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada2",{"Personalizado.2", "Column2", "Column3", "Column4", "Personalizar"}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Colunas Removidas3", {"Valor"}),
    #"Linhas Filtradas4" = Table.SelectRows(#"Erros Removidos", each ([Valor] <> null)),
    #"Personalização Adicionada6" = Table.AddColumn(#"Linhas Filtradas4", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Personalização Adicionada5" = Table.AddColumn(#"Personalização Adicionada6", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada5",{"Column1", "Lançamentos", "Débito", "Crédito", "Valor"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Colunas Reordenadas", each ([Column1] <> null)),
    #"Colunas Removidas4" = Table.RemoveColumns(#"Linhas Filtradas3",{"Column5", "Column6", "Column7"}),
    #"Colunas Renomeadasdnv" = Table.RenameColumns(#"Colunas Removidas4",{"Column1", "Data"})
in
    #"Colunas Renomeadasdnv"
