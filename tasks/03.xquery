(:Főhősök inteligencia szerint sorrendben:)
xquery version "3.1";

declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "json";

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json") 
    return 
    array {
    for $h in $heroes?* order by $h?powerstats?intelligence descending return $h?name
    }