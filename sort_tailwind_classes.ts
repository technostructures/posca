
import * as fs from 'fs/promises'
import { pathToFileURL } from 'url'
const path = require('path')
const process = require('process')
const glob = require('glob')

const file_glob = "./src/**/*.ml"

import { createJiti, type Jiti} from 'jiti'

// COPIED FROM https://github.com/tailwindlabs/prettier-plugin-tailwindcss/blob/63c22ded61a2b5b9eefe1646e5321b1ae0adde19/src/sorting.ts

function bigSign(bigIntValue: bigint) {
  return Number(bigIntValue > 0n) - Number(bigIntValue < 0n)
}

function reorderClasses(classList: string[], { env }: { env: TransformerEnv }) {
  let orderedClasses = 
    env.context.getClassOrder(classList)

  return orderedClasses.sort(([nameA, a], [nameZ, z]) => {
    // Move `...` to the end of the list
    if (nameA === '...' || nameA === '…') return 1
    if (nameZ === '...' || nameZ === '…') return -1

    if (a === z) return 0
    if (a === null) return -1
    if (z === null) return 1
    return bigSign(a - z)
  })
}

function sortClasses(
  classStr: string,
  {
    env,
    ignoreFirst = false,
    ignoreLast = false,
    removeDuplicates = true,
    collapseWhitespace = { start: true, end: true },
  }: {
    env: any
    ignoreFirst?: boolean
    ignoreLast?: boolean
    removeDuplicates?: boolean
    collapseWhitespace?: false | { start: boolean; end: boolean }
  },
): string {
  if (typeof classStr !== 'string' || classStr === '') {
    return classStr
  }

  // Ignore class attributes containing `{{`, to match Prettier behaviour:
  // https://github.com/prettier/prettier/blob/8a88cdce6d4605f206305ebb9204a0cabf96a070/src/language-html/embed/class-names.js#L9
  if (classStr.includes('{{')) {
    return classStr
  }

  if (env.options.tailwindPreserveWhitespace) {
    collapseWhitespace = false
  }

  // This class list is purely whitespace
  // Collapse it to a single space if the option is enabled
  if (/^[\t\r\f\n ]+$/.test(classStr) && collapseWhitespace) {
    return ' '
  }

  let result = ''
  let parts = classStr.split(/([\t\r\f\n ]+)/)
  let classes = parts.filter((_, i) => i % 2 === 0)
  let whitespace = parts.filter((_, i) => i % 2 !== 0)

  if (classes[classes.length - 1] === '') {
    classes.pop()
  }

  if (collapseWhitespace) {
    whitespace = whitespace.map(() => ' ')
  }

  let prefix = ''
  if (ignoreFirst) {
    prefix = `${classes.shift() ?? ''}${whitespace.shift() ?? ''}`
  }

  let suffix = ''
  if (ignoreLast) {
    suffix = `${whitespace.pop() ?? ''}${classes.pop() ?? ''}`
  }

  let { classList, removedIndices } = sortClassList(classes, {
    env,
    removeDuplicates,
  })

  // Remove whitespace that appeared before a removed classes
  whitespace = whitespace.filter((_, index) => !removedIndices.has(index + 1))

  for (let i = 0; i < classList.length; i++) {
    result += `${classList[i]}${whitespace[i] ?? ''}`
  }

  if (collapseWhitespace) {
    prefix = prefix.replace(/\s+$/g, ' ')
    suffix = suffix.replace(/^\s+/g, ' ')

    result = result
      .replace(/^\s+/, collapseWhitespace.start ? '' : ' ')
      .replace(/\s+$/, collapseWhitespace.end ? '' : ' ')
  }

  return prefix + result + suffix
}

function sortClassList(
  classList: string[],
  {
    env,
    removeDuplicates,
  }: {
    env: any
    removeDuplicates: boolean
  },
) {
  // Re-order classes based on the Tailwind CSS configuration
  let orderedClasses = reorderClasses(classList, { env })

  // Remove duplicate Tailwind classes
  if (env.options.tailwindPreserveDuplicates) {
    removeDuplicates = false
  }

  let removedIndices = new Set<number>()

  if (removeDuplicates) {
    let seenClasses = new Set<string>()

    orderedClasses = orderedClasses.filter(([cls, order], index) => {
      if (seenClasses.has(cls)) {
        removedIndices.add(index)
        return false
      }

      // Only consider known classes when removing duplicates
      if (order !== null) {
        seenClasses.add(cls)
      }

      return true
    })
  }

  return {
    classList: orderedClasses.map(([className]) => className),
    removedIndices,
  }
}


// COPIED FROM https://github.com/tailwindlabs/prettier-plugin-tailwindcss/blob/63c22ded61a2b5b9eefe1646e5321b1ae0adde19/src/config.ts

function resolveJsFrom(base: string, id: string): string {
  return path.resolve("./node_modules", id)
}
function resolveCssFrom(base: string, id: string) {
  if (id == "tailwindcss") {
    return path.resolve("./node_modules", "tailwindcss/index.css")
  }

  return path.resolve(base, id)
}

function createLoader<T>({
  legacy,
  jiti,
  filepath,
  onError,
}: {
  legacy: boolean
  jiti: Jiti
  filepath: string
  onError: (id: string, error: unknown, resourceType: string) => T
}) {
  let cacheKey = `${+Date.now()}`

  async function loadFile(id: string, base: string, resourceType: string) {
    try {
      let resolved = resolveJsFrom(base, id)

      let url = pathToFileURL(resolved)
      url.searchParams.append('t', cacheKey)

      return await jiti.import(url.href, { default: true })
    } catch (err) {
      return onError(id, err, resourceType)
    }
  }

  if (legacy) {
    let baseDir = path.dirname(filepath)
    return (id: string) => loadFile(id, baseDir, 'module')
  }

  return async (id: string, base: string, resourceType: string) => {
    return {
      base,
      module: await loadFile(id, base, resourceType),
    }
  }
}

async function loadV4(
  // baseDir: string,
  // pkgDir: string,
  entryPoint: string | null,
) {
  // Import Tailwind — if this is v4 it'll have APIs we can use directly
  // let pkgPath = resolveJsFrom(baseDir, 'tailwindcss')

  // let tw = await import(pathToFileURL(pkgPath).toString())
  let tw = await import('tailwindcss')

  // This is not Tailwind v4
  if (!tw.__unstable__loadDesignSystem) {
    return null
  }

  // If the user doesn't define an entrypoint then we use the default theme
  // entryPoint = entryPoint ?? `${pkgDir}/theme.css`

  // Create a Jiti instance that can be used to load plugins and config files
  let jiti = createJiti(import.meta.url, {
    moduleCache: false,
    fsCache: false,
  })

  let importBasePath = path.dirname(entryPoint)

  // Resolve imports in the entrypoint to a flat CSS tree
  let css = await fs.readFile(entryPoint, 'utf-8')

  // Determine if the v4 API supports resolving `@import`
  // let supportsImports = false
  // try {
  //   await tw.__unstable__loadDesignSystem('@import "./empty";', {
  //     loadStylesheet: () => {
  //       supportsImports = true
  //       return {
  //         base: importBasePath,
  //         content: '',
  //       }
  //     },
  //   })
  // } catch {}
  //
  // if (!supportsImports) {
  //   let resolveImports = postcss([postcssImport()])
  //   let result = await resolveImports.process(css, { from: entryPoint })
  //   css = result.css
  // }

  // Load the design system and set up a compatible context object that is
  // usable by the rest of the plugin
  let design = await tw.__unstable__loadDesignSystem(css, {
    base: importBasePath,

    // v4.0.0-alpha.25+
    loadModule: createLoader({
      legacy: false,
      jiti,
      filepath: entryPoint,
      onError: (id, err, resourceType) => {
        console.error(`Unable to load ${resourceType}: ${id}`, err)

        if (resourceType === 'config') {
          return {}
        } else if (resourceType === 'plugin') {
          return () => {}
        }
      },
    }),

    loadStylesheet: async (id: string, base: string) => {
      let resolved = resolveCssFrom(base, id)

      return {
        base: path.dirname(resolved),
        content: await fs.readFile(resolved, 'utf-8'),
      }
    },

    // v4.0.0-alpha.24 and below
    loadPlugin: createLoader({
      legacy: true,
      jiti,
      filepath: entryPoint,
      onError(id, err) {
        console.error(`Unable to load plugin: ${id}`, err)

        return () => {}
      },
    }),

    loadConfig: createLoader({
      legacy: true,
      jiti,
      filepath: entryPoint,
      onError(id, err) {
        console.error(`Unable to load config: ${id}`, err)

        return {}
      },
    }),
  })

  return {
    context: {
      getClassOrder: (classList: string[]) => design.getClassOrder(classList),
    },

    // Stubs that are not needed for v4
    generateRules: () => [],
  }
}


// CUSTOM

  const entryPoint = "styles/main.css"
  const { context, generateRules } = await loadV4(entryPoint)
  const env = {
    context,
    options: {tailwindPreserveWhitespace: false, tailwindPreserveDuplicates: false }
  }
  const options =   {
    env,
    ignoreFirst : false,
    ignoreLast : false,
    removeDuplicates : true,
    collapseWhitespace : { start: false, end: false },
  }

function sortClassesWrapper(classStr: string) {
  return sortClasses(classStr, options)
}

async function sortClassesInFile(file: string) {
  const file_path = path.resolve(process.cwd(), file)

  // const content = fs.readFileSync(file_path, {encoding: "utf-8"})
  const content = await fs.readFile(file_path, 'utf-8')

  const new_content = content.replaceAll(/"(.*?)"/gs, function (whole_match, match) {
    const match_without_newlines = match.replaceAll(/\\\n\W*/g, "")
    return ("\"" + sortClassesWrapper(match_without_newlines) + "\"")
  })

  fs.writeFile(file_path, new_content)
}

for (let file of glob.sync(file_glob)) {
  sortClassesInFile(file)
}
