SQL and redis work in nvim through dadbod (`modules/nvim/lua/config/databases.lua`), sharing the `<leader>D` keys.

Left to do:
- NOSQL - dadbod supports MongoDB and `.env` Mongo URLs are already listed, but it is untested and `mongosh` is not in the Brewfile.
- DOCKER - Read databases from docker-compose files, for projects with no `.env`.
