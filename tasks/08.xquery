xquery version "3.1";

declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "html";
declare option output:indent "yes";

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json")
return
  <html>
    <head>
      <meta charset="UTF-8"/>
      <title>Szuperhősök - Intelligencia és Kiadó Szerint</title>
      
      <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet"/>
      
    </head>
    <body>
      <div class="container mt-5">
        <h1 class="mb-4">Szuperhősök Listája Kiadó és Intelligencia Szerint</h1>
        
        <table class="table table-striped table-hover">
          <thead>
            <tr class="table-dark">
              <th>Kép</th>
              <th>Kiadó</th>
              <th>Név</th>
              <th>Intelligencia</th>
              <th>Jellem</th>
            </tr>
          </thead>
          <tbody>
            {
              for $h in $heroes?*
              (: Elsődleges rendezés: Kiadó, Másodlagos rendezés: Intelligencia csökkenőben :)
              order by $h?biography?publisher ascending, 
                       $h?powerstats?intelligence descending
              let $image_url := $h?images?xs (: A legkisebb kép URL-jét vesszük :)
              return 
                <tr>
                  <td>
                    {
                      if ($image_url)
                      then <img src="{$image_url}" alt="{$h?name} képe" style="max-height: 50px;"/>
                      else "Nincs kép"
                    }
                  </td>
                  <td>{$h?biography?publisher}</td>
                  <td>{$h?name}</td>
                  <td>{$h?powerstats?intelligence}</td>
                  <td>{$h?biography?alignment}</td>
                </tr>
            }
          </tbody>
        </table>
        
      </div>
    </body>
  </html>