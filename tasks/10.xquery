xquery version "3.1";
declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare option output:method "html";
declare option output:indent "yes";

(: ==================================================================== :)
(:                                FUNCTIONS                             :)
(: ==================================================================== :)

(: Függvény a statisztikai érték csillagokká konvertálásához (0-100 --> 1-5) :)
declare function local:stat-to-stars($stat_value as xs:integer) as xs:integer {
    let $v := $stat_value
    return 
    if ($v > 80) then 5
    else if ($v > 60) then 4
    else if ($v > 40) then 3
    else if ($v > 20) then 2
    else 1
};

(: Függvény a csillagok vizuális megjelenítéséhez (HTML kód generálása) :)
declare function local:render-stars($num_stars as xs:integer) as element()* {
        for $i in 1 to $num_stars return <span class="star-full">★</span>,
        for $i in 1 to (5 - $num_stars) return <span class="star-empty">★</span>
};

(: ==================================================================== :)
(:                                MAIN                         :)
(: ==================================================================== :)

let $heroes := json-doc("https://akabab.github.io/superhero-api/api/all.json")
return
  <html>
    <head>
      <meta charset="UTF-8"/>
      <title>Hősök Csillagos Értékelése (Lapozható)</title>
      
      <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet"/>
      <link href="https://cdn.datatables.net/v/dt/dt-2.3.5/datatables.min.css" rel="stylesheet" integrity="sha384-Lv8lYSJkh1Hc5kB9lk2YbbGdchMRCuAcwUOYWZ3Q/YIfKNVW+6W+V57wxKNv1D8l" crossorigin="anonymous"/>
 
      <style>
        <![CDATA[
          .star-full { color: gold; }
          .star-empty { color: #ccc; }
          .dataTables_wrapper .row { padding-top: 15px; }
        ]]>
      </style>
      
    </head>
    <body>
      <div class="container mt-5">
        <h1 class="mb-4">Szuperhősök Részletes Csillagos Értékelése</h1>
        
        <table id="superheroTable" class="table table-bordered table-hover align-middle">
          <thead>
            <tr class="table-dark">
              <th>Név</th>
              <th>Kép</th>
              <th>Intelligencia</th>
              <th>Erő</th>
              <th>Sebesség</th>
              <th>Tartósság</th>
              <th>Erő (Power)</th>
              <th>Harci tudás</th>
            </tr>
          </thead>
          <tbody>
            {
              for $h in $heroes?*
              let $powerstats := $h?powerstats
              order by $powerstats?intelligence descending
              let $image_url := $h?images?xs
              
              return
                <tr>
                  <td>{$h?name}</td>
                  <td>
                    {
                      if ($image_url)
                      then <img src="{$image_url}" alt="{$h?name} képe" style="max-height: 50px;"/>
                      else "Nincs kép"
                    }
                  </td>
                  
                  
                  <td data-order="{xs:integer($powerstats?intelligence)}">
                    {$powerstats?intelligence} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?intelligence)))})
                  </td>
                  
                 
                  <td data-order="{xs:integer($powerstats?strength)}">
                    {$powerstats?strength} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?strength)))})
                  </td>
                  
                  
                  <td data-order="{xs:integer($powerstats?speed)}">
                    {$powerstats?speed} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?speed)))})
                  </td>
                  
                  
                  <td data-order="{xs:integer($powerstats?durability)}">
                    {$powerstats?durability} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?durability)))})
                  </td>
                  
                  
                  <td data-order="{xs:integer($powerstats?power)}">
                    {$powerstats?power} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?power)))})
                  </td>
                  
                  
                  <td data-order="{xs:integer($powerstats?combat)}">
                    {$powerstats?combat} ({local:render-stars(local:stat-to-stars(xs:integer($powerstats?combat)))})
                  </td>
                </tr>
            }
          </tbody>
        </table>
        
      </div>
      
      
      <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
      <script type="text/javascript" src="https://cdn.datatables.net/2.0.7/js/jquery.dataTables.min.js"></script>
      <script src="https://cdn.datatables.net/v/dt/dt-2.3.5/datatables.min.js" integrity="sha384-qH0inyYSCOpaLgM/WSarLVnq0ULwworkGFzUI+E6bpx0DUCIsJePT0TRDnLnkcU1" crossorigin="anonymous"></script>
    
      <script>
          <![CDATA[
              $(document).ready(function() {
                  $('#superheroTable').DataTable({
                      "pageLength": 10,
                      "columnDefs": [
                          { "orderable": false, "targets": [1] } // Képek oszlop
                      ]
                  });
              });
          ]]>
      </script>
    </body>
  </html>