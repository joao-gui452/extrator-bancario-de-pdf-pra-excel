(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10"}),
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
    #"Linhas Filtradas3" = Table.SelectRows(#"Personalização Adicionada", each ([Personalizar] <> null)),
    #"Personalização Adicionada1" = Table.AddColumn(#"Linhas Filtradas3", "Personalizar.1", each let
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
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Personalização Adicionada1",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos", each ([Column1] <> null)),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas1",{"Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Removidas1",{{"Personalizar.1", Currency.Type}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Tipo Alterado1", "Personalizar.2", each if [Personalizar] = "Aplicação" then [Personalizar.1] else if [Personalizar] = "Resgate" then - [Personalizar.1] else null),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada2",{"Personalizar.1"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Removidas2", each ([Personalizar.2] <> null)),
    #"Personalizaçãi adicionada3" = Table.AddColumn(#"Linhas Filtradas2", "Débito", each if [Personalizar.2] < 0 then [Personalizar.2] else null),
    #"Personalizaçãi adicionada4" = Table.AddColumn(#"Personalizaçãi adicionada3", "Crédito", each if [Personalizar.2] > 0 then [Personalizar.2] else null),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Personalizaçãi adicionada4",{{"Personalizar.2", "Valor"},{"Column1", "Data"}}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Renomeadas",{"Data", "Personalizar", "Débito", "Crédito", "Valor"})
in
    #"Colunas Reordenadas"
