(:Hősök szemszin alapján:)

xquery version "3.1";
declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "json";

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json")
return
  array { 
    for $c in distinct-values($heroes?*?appearance?eyeColor ! fn:lower-case(.))
    let $count := count($heroes?*[fn:lower-case(?appearance?eyeColor) = $c])
    where $c ne ""
    order by $count descending
    return concat(fn:lower-case($c), " (", $count, ")")
  }