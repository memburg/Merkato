sourceText = document.getElementById 'source'
resultText = document.getElementById 'result'
sourceOption = document.getElementById 'source-option'
resultOption = document.getElementById 'result-option'

# Alphabet definitions
EsperantoUpper = ['A','B','C','Ĉ','D','E','F','G','Ĝ','H','Ĥ','I','J','Ĵ','K','L','M','N','O','P','R','S','Ŝ','T','U','Ŭ','V','Z']
EsperantoLower = ['a','b','c','ĉ','d','e','f','g','ĝ','h','ĥ','i','j','ĵ','k','l','m','n','o','p','r','s','ŝ','t','u','ŭ','v','z']
CyrillicUpper  = ['А','Б','Ц','Ч','Д','Е','Ф','Г','Џ','Һ','Х','И','Й','Ж','К','Л','М','Н','О','П','Р','С','Ш','Т','У','Ў','В','З']
CyrillicLower  = ['а','б','ц','ч','д','е','ф','г','џ','һ','х','и','й','ж','к','л','м','н','о','п','р','с','ш','т','у','ў','в','з']
GeorgianAlphabet = ['ა','ბ','გ','დ','ე','ვ','ზ','თ','ი','ლ','მ','ნ','ჲ','ო','ჟ','რ','ს','ჳ','უ','ფ','ქ','შ','ჩ','ც','ხ','ჯ','ჰ','ჶ']

# Build lookup map once
buildMap = (source, target) ->
    map = new Map
    for c, i in source
        if t = target[i]
            map.set c, t
    map

esperantoToCyrillicMap = buildMap EsperantoUpper.concat(EsperantoLower), CyrillicUpper.concat(CyrillicLower)
cyrillicToEsperantoMap = buildMap CyrillicUpper.concat(CyrillicLower), EsperantoUpper.concat(EsperantoLower)
esperantoToGeorgianMap = buildMap EsperantoUpper.concat(EsperantoLower), GeorgianAlphabet.concat(GeorgianAlphabet)
georgianToEsperantoMap = buildMap GeorgianAlphabet, EsperantoLower

# Generic converter using map
convert = (text, map) ->
    [...text].map((c) => map.get(c) or c).join('')

# X-system conversions
xToLower = (text) ->
    text.replace(/cx/gi, 'ĉ').replace(/gx/gi, 'ĝ').replace(/hx/gi, 'ĥ').replace(/jx/gi, 'ĵ').replace(/sx/gi, 'ŝ').replace(/ux/gi, 'ŭ')

xToUpper = (text) ->
    text.replace(/cx/gi, 'Cx').replace(/gx/gi, 'Gx').replace(/hx/gi, 'Hx').replace(/jx/gi, 'Jx').replace(/sx/gi, 'Sx').replace(/ux/gi, 'Ux')

# Convert text between alphabets
convertText = (source, target, text) ->
    # Convert to Esperanto first if needed
    if source != 'Esperanto'
        if source == 'Cyrillic'
            text = convert text, cyrillicToEsperantoMap
        else if source == 'Georgian'
            text = convert text, georgianToEsperantoMap
        else if source == 'X'
            text = xToLower text

    # Convert from Esperanto to target if needed
    if target != 'Esperanto'
        if target == 'Cyrillic'
            text = convert text, esperantoToCyrillicMap
        else if target == 'Georgian'
            text = convert text, esperantoToGeorgianMap
        else if target == 'X'
            text = xToUpper text

    return text

listen = ->
    if sourceText.value == ''
        resultText.value = 'Jot something down'
    else
        resultText.value = convertText(sourceOption.value, resultOption.value, sourceText.value)

sourceText.addEventListener('input', listen)
sourceOption.addEventListener('change', listen)
resultOption.addEventListener('change', listen)