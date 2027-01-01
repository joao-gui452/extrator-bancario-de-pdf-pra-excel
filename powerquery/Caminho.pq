let
    Fonte = Excel.CurrentWorkbook(){[Name="Caminho"]}[Content],
    Consulta = Fonte[Caminho]
in
    Consulta{0}
