local texts = {
    SI_LANGCHECK_TITLE = "Tests de langue",
    SI_LANGCHECK_HELLO = "Bonjour",
    SI_LANGCHECK_BYE = "Au revoir",
    SI_LANGCHECK_COUNT = "<<1>> faits",
    SI_LANGCHECK_SPENT = "%s a dépensé %d or",
    SI_LANGCHECK_LOOT = "Afficher Fury's Loot",
}
for id, text in pairs(texts) do
    SafeAddString(_G[id], text, 1)
end
