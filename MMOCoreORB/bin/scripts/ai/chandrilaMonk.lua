-- Only the watch screenplay assigns a defender. Never acquire a bystander from
-- the threat map (e.g. an initiate healing someone the monks are removing).
targetChandrilaMonk = {
	{id="1934571001", name="Sequence", pid="none"},
	{id="1934571002", name="GetProspectFromDefenders", pid="1934571001"},
	{id="1934571003", name="If", pid="1934571001"},
	{id="1934571004", name="CheckTargetIsValid", pid="1934571003"},
	{id="1934571005", name="SetDefenderFromProspect", pid="1934571001"}
}
addAiTemplate("targetChandrilaMonk", targetChandrilaMonk)
