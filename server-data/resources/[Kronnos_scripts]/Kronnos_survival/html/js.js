/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_survival: js.js.

==========================================================
*/
let segundos = false;
let active = false;

$(function () {
    window.addEventListener("message", function (event) {
        var convertedMinutes = event.data.deathtimer
        var convertedSeconds = event.data.deathtimer
        convertedMinutes = Math.floor(event.data.deathtimer / 60)
        convertedSeconds = Math.floor(event.data.deathtimer % 60)
        var item = event.data;
        if (item.setDisplay) {
            $("#fainting").fadeIn(200);
            $("#popup-1").fadeIn(200);
            $('.progress span').css('width', '100%')
            let porcentage = ((convertedMinutes*60)+convertedSeconds) * 100 / 500;
            $('.progress span').css('width', porcentage+'%')
            progressBar()
            $("#clock").html(`${(convertedMinutes*60)+convertedSeconds} S`);
        } else {
            $("#fainting").stop(true, true).hide();
            $("#popup-1").stop(true, true).hide().removeClass("active");
            active = false
        }
    });
});

function progressBar() {
    if(active) return;
    else{   
        // --console.log(active)
        active = true;
        $('.progress span').css('width', '0')
    }
}

function abrirModal() {
    if (segundos) return
    segundos = true;
    document.getElementById("popup-1").classList.toggle("active");
    setTimeout(function () { segundos = false }, 5000);
}

function fecharModal() {
    document.getElementById("popup-1").classList.toggle("active");
}

function simAceita() {
    document.getElementById("popup-1").classList.toggle("active");
    fetch(`https://${GetParentResourceName()}/ButtonRevive`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json; charset=UTF-8"
        },
        body: JSON.stringify({})
    });
}
