(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}),
    #"Personalização Adicionada5" = Table.AddColumn(#"Data Expandido", "Verificação", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "LANCAMENTOS FUTUROS/PENDENTES",Comparer.OrdinalIgnoreCase) otherwise false),

    resultado = List.AnyTrue(verificacao)
in
    if resultado = true then 1 else null),
    #"Preenchido Abaixo" = Table.FillDown(#"Personalização Adicionada5",{"Verificação"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Preenchido Abaixo", each ([Verificação] = null)),
    #"Colunas Removidas" = Table.RemoveColumns(#"Linhas Filtradas3",{"Id", "Name", "Kind", "Verificação"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Removidas",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Column1"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos", each ([Column1] <> null)),
        #"Personalização Adicionada3" = Table.AddColumn(#"Linhas Filtradas1", "Lançamentos", each let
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
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Personalização Adicionada3", {"Lançamentos"}),


    #"Personalização Adicionada4" = Table.AddColumn(#"Erros Removidos1", "Valor", each let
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
    #"Linhas Filtradas2" = Table.SelectRows(#"Personalização Adicionada4", each not Text.Contains([Lançamentos], "saldo anterior",Comparer.OrdinalIgnoreCase)),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas2",{"Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}),
    #"Dividir Coluna por Delimitador" = Table.SplitColumn(#"Colunas Removidas1", "Valor", Splitter.SplitTextByEachDelimiter({" "}, QuoteStyle.Csv, true), {"Valor", "Personalizar.1.2"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Dividir Coluna por Delimitador",{{"Valor", Currency.Type}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado", "Débito", each if [Personalizar.1.2] ="D" then [Valor] else null),
    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Crédito", each if [Personalizar.1.2] = "C" then [Valor] else null),
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada1", "Personalizar", each if [Personalizar.1.2] = "D" then -[Valor] else [Valor]),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada2",{"Valor", "Personalizar.1.2"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Removidas2",{{"Personalizar", "Valor"}, {"Column1", "Data"}})
in
    #"Colunas Renomeadas"
