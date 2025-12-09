(:Főhős jellem szerinti agregált lista:)
xquery version "3.1";
declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "json";

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json")
return
  array { 
    for $a in distinct-values($heroes?*?biography?alignment)
    let $count := count($heroes?*[?biography?alignment = $a])
    where $a ne ""
    return map { "alignment": $a, "count": $count }
  }