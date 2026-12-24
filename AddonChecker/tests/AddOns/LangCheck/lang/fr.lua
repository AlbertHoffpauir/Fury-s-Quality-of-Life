local texts = {
    SI_LANGCHECK_TITLE = "Tests de langue",
    SI_LANGCHECK_HELLO = "Bonjour",
    SI_LANGCHECK_BYE = "Au revoir",
}
for id, text in pairs(texts) do
    SafeAddString(_G[id], text, 1)
end
