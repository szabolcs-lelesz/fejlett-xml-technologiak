xquery version "3.1";
declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "html";
declare option output:indent "yes";

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json")
return
  <html>
    <head>
      <meta charset="UTF-8"/>
      <title>Kiadónkénti Legerősebb Hősök Rank Szerint</title>
      <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet"/>
      <style>
        <![CDATA[
          .global-max-hero {
            font-weight: bold;
            color: red;
            font-size: 1.1em;
          }
        ]]>
      </style>
    </head>
    <body>
      <div class="container mt-5">
        <h1 class="mb-4">Kiadónkénti Legmagasabb Rank-kal Rendelkező Hősök (Rank szerint rendezve)</h1>
        <p class="small">A lista a hősök Rank értéke szerint csökkenő sorrendben van. A **piros kiemelés** a globálisan legmagasabb rankkal rendelkező hőst jelöli.</p>

        <table class="table table-bordered table-hover align-middle">
          <thead>
            <tr class="table-dark">
              <th>Kép</th>
              <th>Kiadó</th>
              <th>Hős neve</th>
              <th>Számított Rank (Átlag)</th>
            </tr>
          </thead>
          <tbody>
            {
              (: 1. Számoljuk ki a Rank-ot minden hősre :)
              let $ranked_heroes := 
                for $h in $heroes?*
                let $rank := fn:avg($h?powerstats?* ! xs:integer(.))
                return map:put($h, "rank", $rank)
              
              (: 2. Határozzuk meg a globális maximumot :)
              let $global_max_rank := fn:max($ranked_heroes?rank)
              
              (: 3. Csoportosítás kiadó szerint és a csoport maximális rankjának meghatározása :)
              for $h_group in $ranked_heroes
              group by $publisher := $h_group?biography?publisher
              where $publisher ne ""
              let $max_rank := fn:max($h_group?rank)
              
              (: JAVÍTOTT RÉSZ: Rendezés a csoport (kiadó) maximális rankja szerint CSÖKKENŐBEN. :)
              order by $max_rank descending, $publisher ascending 
              
              return
                for $hero in $h_group 
                where $hero?rank = $max_rank (: Csak a kiadó legerősebb hőseit vesszük :)
                
                let $image_url := $hero?images?xs
                let $is_global_max := $hero?rank = $global_max_rank
                
                return
                  <tr>
                    <td>
                      {
                        if ($image_url)
                        then <img src="{$image_url}" alt="{$hero?name} képe" style="max-height: 50px;"/>
                        else "Nincs kép"
                      }
                    </td>
                    <td>{$publisher}</td>
                    <td>
                      {
                        if ($is_global_max)
                        then <span class="global-max-hero">{$hero?name}</span>
                        else $hero?name
                      }
                    </td>
                    <td>{fn:format-number($hero?rank, '0.0')}</td>
                  </tr>
            }
          </tbody>
        </table>
        
      </div>
    </body>
  </html>