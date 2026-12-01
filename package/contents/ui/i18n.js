.pragma library

// Textos escritos em inglês no código; esta tabela cobre o português.
// Para outro idioma, acrescente uma tabela e escolha por `language`.
var portuguese = {
    "%1 cores": "%1 núcleos",
    "%1 of %2": "%1 de %2",
    "%1: temperature": "%1: temperatura",
    "%1: usage": "%1: uso",
    "%1: video memory": "%1: memória de vídeo",
    "Apps": "Aplicativos",
    "Bars": "Barras",
    "Change color with usage (green → red)": "Mudar de cor conforme o uso (verde → vermelho)",
    "Columns": "Colunas",
    "Configure panel": "Configurar barra",
    "DISK": "DISCO",
    "Disk": "Disco",
    "Disk: read and write": "Disco: leitura e escrita",
    "Disk: used space": "Disco: espaço usado",
    "Downloaded": "Baixado",
    "Fan %1": "Ventoinha %1",
    "Frequency": "Frequência",
    "Graph": "Gráfico",
    "Laptop: keeping the NVIDIA GPU in the panel queries it all the time, which may stop it from sleeping and drain the battery. If unchecked, it is only queried while the popup is open.": "Notebook: deixar a NVIDIA marcada na barra a consulta o tempo todo e pode impedir que ela durma, gastando bateria. Desmarcada, só é consultada com a janela aberta.",
    "Load 1, 5 and 15 min": "Carga 1, 5 e 15 min",
    "Max": "Máxima",
    "Memory": "Memória",
    "NET": "REDE",
    "Network": "Rede",
    "Network: download and upload": "Rede: download e upload",
    "Panel": "Barra",
    "Panel style": "Visual na barra",
    "Peak": "Pico",
    "Power": "Consumo",
    "R": "L",
    "RAM memory": "Memória RAM",
    "Read": "Leitura",
    "Rings": "Anéis",
    "Show names (CPU, RAM…)": "Mostrar nomes (CPU, RAM…)",
    "Signal": "Sinal",
    "System": "Sistema",
    "System monitor": "Monitor do sistema",
    "Temperature": "Temperatura",
    "Text only": "Só texto",
    "The popup always shows everything. Arrows change the order in the panel.": "A janela do widget sempre mostra tudo. As setas mudam a ordem na barra.",
    "Update every (seconds):": "Atualizar a cada (segundos):",
    "Uploaded": "Enviado",
    "Uptime": "Ligado há",
    "Video decoding": "Decodificação de vídeo",
    "Video memory": "Memória de vídeo",
    "W": "E",
    "What to show in the panel": "O que mostrar na barra",
    "Write": "Escrita",
    "connected": "conectada"
}

var language = String(Qt.locale().uiLanguages[0] || Qt.locale().name)
var isPortuguese = language.indexOf("pt") === 0

function tr(text) {
    var result = isPortuguese && portuguese[text] !== undefined ? portuguese[text] : text
    for (var i = 1; i < arguments.length; i++)
        result = result.replace("%" + i, arguments[i])
    return result
}
