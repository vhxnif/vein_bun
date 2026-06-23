export def main [
  nav: path # nav html
] {

  let path = $nav | path dirname 
  let f = $nav | path basename | parse '{name}.{ext}' | get 0
  let outfile = [$path $"($f.name).md"] | path join

  ^pandoc -f html -t markdown -L ./clean_nav.lua -o $outfile $nav
  print $"save ($outfile)"

  let urlfile = $"([$path url_file.json] | path join)" 
  open $outfile
  | where $it.element == 'link'  
  | get attributes.url
  | each { |x|
    {
      url: $"https://bun.sh($x).md"
      file: $"($x | split words | str join "_" ).md"
    }
  }
  | save -f $urlfile
 
  print $"save ($urlfile)"

  open $urlfile
  | par-each { |x|
    let file = [$path $x.file] | path join

    if ($file | path exists ) {
      print $"exists ($file)"
    } else {
      try {
        http get $x.url | save -f $file    
        print $"save ($file)"
      } catch {
        print $"error ($file)"
      }
    }
  }
  ignore
}
