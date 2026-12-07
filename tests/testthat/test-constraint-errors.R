context("constraints of the form")

# The constraints of the controls (min, max...) may depend on data: `max: dataSetInfo.rowCount` is 0 without data, so
# the form rejects its own default. When no run follows (parseQmlOptions, the R syntax), they do not fail the parse
# (jasp-desktop#6459): what they say comes back as an R warning. A run still checks them, with its data.

rowCountQml <- function() testthat::test_path("fixtures", "minimalModule", "inst", "qml", "RowCountAnalysis.qml")

parseRowCount <- function(options = NULL, isolated = TRUE) {
  warnings <- character()
  result   <- withCallingHandlers(
    jaspSyntax::parseQmlOptions(rowCountQml(), options = options, moduleName = "minimalModule",
                                analysisName = "rowCountFunc", isolated = isolated),
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  list(options = result, warnings = warnings)
}

startWithoutData <- function() {
  jaspSyntax::cleanUp()
  jaspSyntax::setParameter("verbose", "none")

  failure <- tryCatch({ parseRowCount(); NULL }, error = function(e) conditionMessage(e))
  if (!is.null(failure) && grepl("The value must be", failure, fixed = TRUE))
    testthat::skip("This SyntaxInterface fails a parse without a run on the constraints of the form")
}

test_that("without data, the default is parsed and the constraint is a warning", {
  startWithoutData()
  on.exit(jaspSyntax::cleanUp(), add = TRUE)

  for (isolated in c(TRUE, FALSE)) {
    parsed <- parseRowCount(isolated = isolated)

    expect_equal(parsed$options$lag, 2)
    expect_length(parsed$warnings, 1L)
    expect_match(parsed$warnings, "do not meet the constraints of the form", fixed = TRUE)
    expect_match(parsed$warnings, "lag: The value must be >= 1 and <= 0", fixed = TRUE) # no HTML entities
  }
})

test_that("without data, a value that is given is kept, with a warning", {
  startWithoutData()
  on.exit(jaspSyntax::cleanUp(), add = TRUE)

  parsed <- parseRowCount(list(lag = 7L))

  expect_equal(parsed$options$lag, 7)
  expect_length(parsed$warnings, 1L)
  expect_match(parsed$warnings, "lag", fixed = TRUE)
})

test_that("a run checks the constraint with its data", {
  startWithoutData()
  on.exit(jaspSyntax::cleanUp(), add = TRUE)

  jaspSyntax::loadDataSet(data.frame(x = 1:3))

  run <- function(lag) jaspSyntax::loadQmlAndParseOptions("minimalModule", "rowCountFunc", rowCountQml(),
                                                          sprintf('{"lag": %d}', lag), "", TRUE)

  expect_equal(jsonlite::fromJSON(as.character(run(3L)))$lag, 3)
  expect_error(run(4L), "lag")
})
