/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_animacoes: script.js.

==========================================================
*/
var app = new Vue({
    el: '#app',
    data: {
        show: false,
        table: []
    }
  })

function confirm_an(anim) {

    app.show = false

    fetch('https://mamute_animacoes/confirm', {
        headers: { "Content-Type": "application/json" },
        method: 'POST',
        body: JSON.stringify(anim)
    })

}

  function close() {
    app.show = false
    fetch('https://mamute_animacoes/close', { method: 'POST' })
  }

document.addEventListener("DOMContentLoaded", function(){

    window.addEventListener("message", function(event) {

    app.show = event.data.showNUI
    
    if(app.show) {
        app.table = event.data.table
    }

    document.onkeyup = function(data) {
      if (data.which == 27) {
        close()
      }
    }


    })
  })