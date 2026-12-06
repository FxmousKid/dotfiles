-- Its bundled IntelliJ core rejects JDK 25+, so run it on the newest SDKMAN 21.x.
local java_dir = (os.getenv("SDKMAN_DIR") or (os.getenv("HOME") .. "/.sdkman")) .. "/candidates/java"
local jdk21
for _, dir in ipairs(vim.fn.glob(java_dir .. "/21*", true, true)) do
	if vim.fn.isdirectory(dir) == 1 then
		jdk21 = dir
	end
end

return {
	root_markers = { "settings.gradle", "settings.gradle.kts", "build.xml", "pom.xml", "build.gradle", "build.gradle.kts", ".git" },
	init_options = { storagePath = vim.fn.stdpath("cache") .. "/kotlin-language-server" },
	cmd_env = jdk21 and { JAVA_HOME = jdk21 } or nil,
}
