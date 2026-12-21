sourceText = document.getElementById 'source'
resultText = document.getElementById 'result'
sourceLayer = document.getElementById 'source-highlight'
resultLayer = document.getElementById 'result-highlight'
sourceOption = document.getElementById 'source-option'
resultOption = document.getElementById 'result-option'
swapButton = document.getElementById 'swap'
copyButton = document.getElementById 'copy'
clearButton = document.getElementById 'clear'
statusEl = document.getElementById 'status'

STORAGE_KEY = 'merkato-draft'

# Alphabet definitions
EsperantoUpper = ['A','B','C','Ĉ','D','E','F','G','Ĝ','H','Ĥ','I','J','Ĵ','K','L','M','N','O','P','R','S','Ŝ','T','U','Ŭ','V','Z']
EsperantoLower = ['a','b','c','ĉ','d','e','f','g','ĝ','h','ĥ','i','j','ĵ','k','l','m','n','o','p','r','s','ŝ','t','u','ŭ','v','z']
CyrillicUpper  = ['А','Б','Ц','Ч','Д','Е','Ф','Г','Џ','Һ','Х','И','Й','Ж','К','Л','М','Н','О','П','Р','С','Ш','Т','У','Ў','В','З']
CyrillicLower  = ['а','б','ц','ч','д','е','ф','г','џ','һ','х','и','й','ж','к','л','м','н','о','п','р','с','ш','т','у','ў','в','з']
GeorgianAlphabet = ['ა','ბ','ც','ჩ','დ','ე','ფ','გ','ჯ','ჰ','ხ','ი','ჲ','ჟ','კ','ლ','მ','ნ','ო','პ','რ','ს','შ','ტ','უ','ჳ','ვ','ზ']
GeorgianUpper = GeorgianAlphabet.map (c) -> c.toUpperCase()

# Build lookup map once
buildMap = (source, target) ->
    map = new Map
    for c, i in source
        if t = target[i]
            map.set c, t
    map

esperantoToCyrillicMap = buildMap EsperantoUpper.concat(EsperantoLower), CyrillicUpper.concat(CyrillicLower)
cyrillicToEsperantoMap = buildMap CyrillicUpper.concat(CyrillicLower), EsperantoUpper.concat(EsperantoLower)
esperantoToGeorgianMap = buildMap EsperantoUpper.concat(EsperantoLower), GeorgianUpper.concat(GeorgianAlphabet)
georgianToEsperantoMap = buildMap GeorgianUpper.concat(GeorgianAlphabet), EsperantoUpper.concat(EsperantoLower)

# Generic converter using map
convert = (text, map) ->
    [...text].map((c) => map.get(c) or c).join('')

# X-system conversions
xAccents =
    'ĉ': 'cx'
    'ĝ': 'gx'
    'ĥ': 'hx'
    'ĵ': 'jx'
    'ŝ': 'sx'
    'ŭ': 'ux'
    'Ĉ': 'Cx'
    'Ĝ': 'Gx'
    'Ĥ': 'Hx'
    'Ĵ': 'Jx'
    'Ŝ': 'Sx'
    'Ŭ': 'Ux'

xBase =
    c: 'ĉ'
    g: 'ĝ'
    h: 'ĥ'
    j: 'ĵ'
    s: 'ŝ'
    u: 'ŭ'

esperantoToX = (text) ->
    text.replace /[ĉĝĥĵŝŭĈĜĤĴŜŬ]/g, (c) -> xAccents[c]

xToEsperanto = (text) ->
    text.replace /([cghjsu])x/gi, (match, letter) ->
        base = xBase[letter.toLowerCase()]
        if letter == letter.toUpperCase() then base.toUpperCase() else base

# Convert text between alphabets
convertText = (source, target, text) ->
    return text if source == target
    text = text.normalize 'NFC'

    # Convert to Esperanto first if needed
    if source != 'Esperanto'
        if source == 'Cyrillic'
            text = convert text, cyrillicToEsperantoMap
        else if source == 'Georgian'
            text = convert text, georgianToEsperantoMap
        else if source == 'X'
            text = xToEsperanto text

    # Convert from Esperanto to target if needed
    if target != 'Esperanto'
        if target == 'Cyrillic'
            text = convert text, esperantoToCyrillicMap
        else if target == 'Georgian'
            text = convert text, esperantoToGeorgianMap
        else if target == 'X'
            text = esperantoToX text
    else if source != 'Esperanto'
        text = xToEsperanto text

    return text

scriptLabel = (select) ->
    select.options[select.selectedIndex].textContent

langFor = (script) ->
    switch script
        when 'Esperanto' then 'eo'
        when 'Georgian' then 'ka'
        when 'Cyrillic' then 'und-Cyrl'
        else 'und-Latn'

updateLangs = ->
    sourceText.lang = langFor sourceOption.value
    resultText.lang = langFor resultOption.value

activeWord = -1

syncLayers = ->
    sourceLayer.scrollTop = sourceText.scrollTop if sourceLayer
    resultLayer.scrollTop = resultText.scrollTop if resultLayer

syncLayerSize = (el, layer) ->
    return unless layer
    return if typeof getComputedStyle == 'undefined'
    style = getComputedStyle el
    border = (parseFloat(style.borderLeftWidth) or 0) + (parseFloat(style.borderRightWidth) or 0)
    width = "#{el.clientWidth + border}px"
    if layer.style.width != width
        layer.style.width = width
        layer._boxes = null

renderLayer = (el, layer) ->
    return unless layer
    layer.textContent = ''
    words = []
    text = el.value
    pattern = /\S+/g
    last = 0
    while match = pattern.exec text
        layer.appendChild document.createTextNode text.slice(last, match.index)
        span = document.createElement 'span'
        span.className = 'word'
        span.textContent = match[0]
        layer.appendChild span
        words.push span
        last = match.index + match[0].length
    layer.appendChild document.createTextNode text.slice(last)
    layer._words = words
    layer._boxes = null
    layer._active = -1

renderLayers = ->
    renderLayer sourceText, sourceLayer
    renderLayer resultText, resultLayer
    activeWord = -1
    syncLayerSize sourceText, sourceLayer
    syncLayerSize resultText, resultLayer
    syncLayers()

boxesFor = (layer) ->
    return layer._boxes if layer._boxes
    layerRect = layer.getBoundingClientRect()
    boxes = []
    words = layer._words or []
    for span, index in words
        for rect in span.getClientRects()
            boxes.push
                index: index
                top: rect.top - layerRect.top + layer.scrollTop
                bottom: rect.bottom - layerRect.top + layer.scrollTop
                left: rect.left - layerRect.left + layer.scrollLeft
                right: rect.right - layerRect.left + layer.scrollLeft
    layer._boxes = boxes
    boxes

wordAt = (layer, event) ->
    return -1 unless layer
    rect = layer.getBoundingClientRect()
    x = event.clientX - rect.left + layer.scrollLeft
    y = event.clientY - rect.top + layer.scrollTop
    for box in boxesFor(layer)
        if y >= box.top and y <= box.bottom and x >= box.left and x <= box.right
            return box.index
    -1

highlightWord = (index) ->
    return if index == activeWord
    activeWord = index
    for layer in [sourceLayer, resultLayer]
        continue unless layer
        words = layer._words or []
        if layer._active? and words[layer._active]
            words[layer._active].classList.remove 'is-active'
        if index >= 0 and words[index]?
            words[index].classList.add 'is-active'
        layer._active = index

saveDraft = ->
    try
        if sourceText.value.trim() == ''
            localStorage.removeItem STORAGE_KEY
        else
            localStorage.setItem STORAGE_KEY, JSON.stringify
                source: sourceText.value
                from: sourceOption.value
                to: resultOption.value
    catch error
        null

hasOption = (select, value) ->
    [].some.call select.options, (option) -> option.value == value

restoreDraft = ->
    try
        raw = localStorage.getItem STORAGE_KEY
        return unless raw
        saved = JSON.parse raw
        if saved.from and hasOption sourceOption, saved.from
            sourceOption.value = saved.from
        if saved.to and hasOption resultOption, saved.to
            resultOption.value = saved.to
        if typeof saved.source == 'string'
            sourceText.value = saved.source
    catch error
        null

statusTimer = null
resetCopyLabel = null

announce = (text) ->
    clearTimeout statusTimer
    statusTimer = setTimeout (-> statusEl.textContent = text), 500

flap = (group) ->
    return unless group
    group.classList.remove 'is-flapping'
    group.offsetWidth
    group.classList.add 'is-flapping'

copyResult = ->
    clearTimeout statusTimer
    if resultText.value == ''
        statusEl.textContent = 'Nothing to copy'
        return

    setCopyLabel = (label) ->
        copyButton.textContent = label
        clearTimeout resetCopyLabel
        resetCopyLabel = setTimeout (-> copyButton.textContent = 'Copy'), 2000

    onCopied = ->
        setCopyLabel 'Copied'
        statusEl.textContent = 'Copied converted text'

    onFailed = ->
        resultText.focus()
        resultText.select()
        try
            if document.execCommand 'copy'
                onCopied()
                return
        catch error
            null
        setCopyLabel 'Copy failed'
        statusEl.textContent = 'Copy failed. Select the text and copy manually.'

    if navigator.clipboard and navigator.clipboard.writeText
        try
            navigator.clipboard.writeText(resultText.value).then onCopied, onFailed
        catch error
            onFailed()
    else
        onFailed()

listen = ->
    if copyButton.textContent == 'Copied'
        clearTimeout resetCopyLabel
        copyButton.textContent = 'Copy'
    if sourceText.value == ''
        resultText.value = ''
        clearTimeout statusTimer
        statusEl.textContent = ''
    else
        resultText.value = convertText sourceOption.value, resultOption.value, sourceText.value
        announce "Converted to #{scriptLabel resultOption}"
    updateLangs()
    saveDraft()
    renderLayers()
    copyButton.disabled = resultText.value == ''

keepScroll = (from, to) ->
    to.scrollTop = from.scrollTop if Math.abs(to.scrollTop - from.scrollTop) > 1

syncScroll = (from, to) ->
    keepScroll from, to
    syncLayers()
    highlightWord -1

sourceText.addEventListener 'input', listen
sourceText.addEventListener 'scroll', -> syncScroll sourceText, resultText
resultText.addEventListener 'scroll', -> syncScroll resultText, sourceText
sourceText.addEventListener 'mousemove', (event) -> highlightWord wordAt sourceLayer, event
sourceText.addEventListener 'mouseleave', -> highlightWord -1
resultText.addEventListener 'mousemove', (event) -> highlightWord wordAt resultLayer, event
resultText.addEventListener 'mouseleave', -> highlightWord -1
sourceOption.addEventListener 'change', ->
    flap sourceOption.closest '.selector-group'
    listen()
resultOption.addEventListener 'change', ->
    flap resultOption.closest '.selector-group'
    listen()

swapButton.addEventListener 'click', ->
    from = sourceOption.value
    sourceOption.value = resultOption.value
    resultOption.value = from
    sourceText.value = resultText.value
    flap sourceOption.closest '.selector-group'
    flap resultOption.closest '.selector-group'
    listen()
    sourceText.focus()

copyButton.addEventListener 'click', copyResult

clearButton.addEventListener 'click', ->
    if sourceText.value.trim() != '' and not confirm 'Clear input and converted text?'
        return
    sourceText.value = ''
    listen()
    sourceText.focus()

if typeof window != 'undefined'
    window.addEventListener 'resize', ->
        syncLayerSize sourceText, sourceLayer
        syncLayerSize resultText, resultLayer
        sourceLayer._boxes = null if sourceLayer
        resultLayer._boxes = null if resultLayer

restoreDraft()
listen()
