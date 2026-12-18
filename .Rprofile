# options --------------------------------------------------------------

local({
  r <- getOption("repos")
  r["CRAN"] <- "https://cloud.r-project.org/"
  options(
    repos = r,
    max.print = 500,
    help_type = "html"
  )
})

# open urls and help in a tmux split, else keep r's default browser
if (nzchar(Sys.getenv("TMUX")) && nzchar(Sys.which("w3m"))) {
  options(
    browser = function(url) {
      cmd <- sprintf("w3m %s", shQuote(url))
      system2("tmux", c("split-window", "-bh", shQuote(cmd)))
      system2("tmux", c("select-layout", "main-vertical"))
    }
  )
}

# wide screen
if (Sys.info()["nodename"] == "desktop") options(width = 125)

# utilities ------------------------------------------------------------

# attached to the search path, so rm(list = ls()) leaves them alone
local({
  .env <- new.env(parent = baseenv())

  .env$`%~%` <- function(x, pattern) {
    grepl(pattern, x, ignore.case = TRUE)
  }

  .env$`%nin%` <- Negate(`%in%`)

  .env$get_input <- function(input, cache_dir = ".Rcache") {

    # sort files
    input_to_remove <- sort_input(input, "remove", cache_dir)
    input_to_restore <- sort_input(input, "restore", cache_dir)
    input_to_read <- sort_input(input, "read", cache_dir)

    # remove
    if (length(input_to_remove) > 0) {
      # from env
      rm(list = names(input_to_remove), envir = .GlobalEnv)
      # from cache
      purrr::walk(input_to_remove, fs::file_delete)
      cat("\nremoved:", names(input_to_remove), sep = "\n")
    }

    # restore
    if (length(input_to_restore) > 0) {
      purrr::iwalk(input_to_restore, \(x, idx) {
        assign(idx, readRDS(x), envir = .GlobalEnv)
    })
      cat("\nrestored:", names(input_to_restore), sep = "\n")
    }

    # read
    if (length(input_to_read) > 0) {
      purrr::iwalk(input_to_read, \(x, idx) {
        object <- read(x, idx)
        saveRDS(object, fs::path(cache_dir, stringr::str_c(idx, ".rds")))
      })
      cat("\nread:", names(input_to_read), sep = "\n")
    }
  }

  # helper functions

  sort_input <- function(input, bin, cache_dir) {
    # remove
    fs::dir_create(cache_dir)
    cache_objects <- fs::dir_ls(cache_dir, all = TRUE) |>
      (\(x) purrr::set_names(x, fs::path_ext_remove(fs::path_file(x))))()
    remove_names <- setdiff(names(cache_objects), names(input))
    input_to_remove <- cache_objects[remove_names]

    # restore
    keep_names <- intersect(names(cache_objects), names(input))
    keep_times <- purrr::map_vec(cache_objects[keep_names],
                           \(x) fs::file_info(x)$modification_time)
    input_times <- purrr::map_vec(input[keep_names],
                          \(x) fs::file_info(x)$modification_time)
    update_names <- keep_names[input_times > keep_times]
    loaded_names <- intersect(keep_names, ls(.GlobalEnv))
    input_to_restore <- cache_objects[setdiff(keep_names,
                                              union(update_names,
                                                    loaded_names))]

    # read
    new_names <- setdiff(names(input), names(cache_objects))
    # input[union(new_names, update_names)] can result in NA of length 1
    input_to_read <- input[c(new_names, update_names)]

    # return
    switch(bin,
           remove = input_to_remove,
           restore = input_to_restore,
           read = input_to_read
    )
  }

  read <- function(path, name) {
    ext <- fs::path_ext(stringr::str_to_lower(path))
    if (stringr::str_detect(ext, "xls")) {
      object <- path |>
        readxl::excel_sheets() |>
        purrr::set_names() |>
        purrr::map(\(sheet)
          readxl::read_excel(path, sheet = sheet, col_types = "text")
        ) |>
        (\(wb) if (length(wb) == 1L) purrr::list_c(wb) else wb)()
    } else if (stringr::str_detect(ext, "csv")) {
      object <- path |>
        readr::read_csv(col_types = readr::cols(.default = "c"),
                        trim_ws = TRUE,
                        progress = FALSE)
    } else if (stringr::str_detect(ext, "txt")) {
      object <- path |>
        readr::read_tsv(col_types = readr::cols(.default = "c"),
                        trim_ws = TRUE,
                        progress = FALSE)
    } else {
      object <- path |>
        readr::read_delim(col_types = readr::cols(.default = "c"),
                        trim_ws = TRUE,
                        progress = FALSE)
    }
    assign(name, object, envir = .GlobalEnv)
    return(object)
  }

  attach(.env, name = "utils", warn.conflicts = FALSE)
  lockEnvironment(.env, bindings = TRUE)
})
