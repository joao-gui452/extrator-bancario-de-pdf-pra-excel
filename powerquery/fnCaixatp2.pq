(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Removidas",{{"Column1", type date}}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Column1"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos1", each ([Column1] <> null)),
    #"Personalização Adicionada" = Table.AddColumn(#"Linhas Filtradas1", "Personalizar", each let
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
    #"Linhas Filtradas2" = Table.SelectRows(#"Personalização Adicionada1", each ([Personalizar.1] <> null)),
    #"Texto Inserido Antes do Delimitador" = Table.AddColumn(#"Linhas Filtradas2", "Texto Antes do Delimitador", each Text.BeforeDelimiter([Personalizar.1], " C"), type text),
    #"Personalização Adicionada5" = Table.AddColumn(#"Texto Inserido Antes do Delimitador", "Personalizar.4", each if Text.Contains([Texto Antes do Delimitador], "D") then [Texto Antes do Delimitador] else null),
    #"Texto Extraído Antes do Delimitador1" = Table.TransformColumns(#"Personalização Adicionada5", {{"Personalizar.4", each Text.BeforeDelimiter(_, " D"), type text}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Texto Extraído Antes do Delimitador1", "Personalizar.2", each if [Personalizar.4] = "" then [Texto Antes do Delimitador] else ""),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Personalização Adicionada2",{ {"Personalizar.4", "Débito"}, {"Personalizar.2", "Crédito"}, {"Personalizar", "Lançamentos"}, {"Column1", "Data"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Tipo Alterado1", "Valor", each if [Crédito] = null then -[Débito] else [Crédito]),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Personalização Adicionada3",{{"Data", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Data"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Erros Removidos",{"Personalizar.1", "Column3", "Column2", "Column4", "Column5", "Column6", "Column7", "Column8"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas2",{"Data", "Lançamentos", "Texto Antes do Delimitador", "Crédito", "Débito", "Valor"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Colunas Reordenadas",{"Texto Antes do Delimitador"}),
    #"Colunas Reordenadas1" = Table.ReorderColumns(#"Colunas Removidas1",{"Data", "Lançamentos", "Débito", "Crédito", "Valor"})
in
    #"Colunas Reordenadas1"
