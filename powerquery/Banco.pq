let
    Fonte = Excel.CurrentWorkbook(){[Name="Banco"]}[Content],
    Banco = Fonte[Banco]
in
    Banco{0}
