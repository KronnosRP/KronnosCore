/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_hud: script.js.

==========================================================
*/
$(document).ready(function(){
  var $heal = $("#vida");
  var $boxArmor = $("#colete");
  var $fome = $("#fome");
  var $sede = $("#sede");
  var $stamina = $("#stamina");

  window.addEventListener('message', function(event){
    var data = event.data || {};

    if (data.display === true) {
      if (!$('.hud').is(':visible')) $('.hud').show();
      if (!$('body').is(':visible')) $('body').show();
    } else {
      if ($('.hud').is(':visible')) $('.hud').hide();
      return;
    }

    if (data.incar) {
      $("#car").css("display", "flex");
    } else {
      $("#car").css("display", "none");
    }

    if (data.cinto === true) {
      $('.cintoon').css('display', 'block');
      $('.cintooff').css('display', 'none');
      $('#cinto-status').addClass('active');
      $('#cinto-texto').html('PRESO');
    } else {
      $('.cintooff').css('display', 'block');
      $('.cintoon').css('display', 'none');
      $('#cinto-status').removeClass('active');
      $('#cinto-texto').html('SOLTO');
    }

    $('#cinto-status').css('display', data.moto ? 'none' : 'flex');
    $('.vehicle-status').toggleClass('is-bike', Boolean(data.moto));

    if (data.farol === 0) {
      $('.farol-icone').css('opacity', '0.4');
      $('.farol-icone').css('background-image', 'url(imagens/faroloff.png)');
      $('#farol-status').removeClass('active');
      $('#farol-texto').html('OFF');
    } else if (data.farol === 1) {
      $('.farol-icone').css('opacity', '1');
      $('.farol-icone').css('background-image', 'url(imagens/farolon.png)');
      $('#farol-status').addClass('active');
      $('#farol-texto').html('BAIXO');
    } else if (data.farol === 2) {
      $('.farol-icone').css('opacity', '1');
      $('.farol-icone').css('background-image', 'url(imagens/farolalto.png)');
      $('#farol-status').addClass('active');
      $('#farol-texto').html('ALTO');
    }

    $("#km").html(clampNumber(data.speed, 0, 999));
    $("#marcha").html(data.marcha || 'N');

    var rpm = clampNumber(data.rpm, 0, 100);
    var fuel = clampNumber(data.gas, 0, 100);
    var engine = clampNumber(data.motor, 0, 100);

    $("#rpm").css("width", rpm + "%");
    $("#rpm-valor").html(rpm + "%");
    $("#combustivel-valor").html(fuel + "%");
    $("#motor").css("width", engine + "%");
    $("#motor-valor").html(engine + "%");
    $(".car-panel").toggleClass("engine-off", data.motorLigado === false);
    $("#combustivel").toggleClass("warning", fuel <= 20);
    $("#motor").toggleClass("warning", engine <= 35);

    $boxArmor.css("width", clampNumber(data.armor, 0, 100) + "%");
    $heal.css("width", clampNumber(data.heal, 0, 100) + "%");
    $fome.css("width", (100 - clampNumber(data.hunger, 0, 100)) + "%");
    $sede.css("width", (100 - clampNumber(data.thirst, 0, 100)) + "%");
    $stamina.css("width", clampNumber(data.stamina, 0, 100) + "%");
    $("#combustivel").css("width", fuel + "%");

    $("#tempo").html(formatClock(data.hora, data.minuto));
    $("#endereco").html(data.rua || 'Local desconhecido');

    $("#hud-passaporte").html(data.passaporte ? data.passaporte : '--');
    $("#hud-banco").html(formatMoney(data.diamante));
    $("#hud-voip").html(formatVoice(data.voip));
    $("#hud-frequencia").html(formatRadio(data.frequencia));

    $("#hud-voip").css('color', data.falando ? 'rgb(74, 184, 255)' : '#fff');
    $("#hud-frequencia").css('color', data.radioFalando ? 'rgb(74, 184, 255)' : '#fff');
  });

  function clampNumber(value, min, max) {
    var n = parseInt(value, 10);
    if (isNaN(n)) n = min;
    return Math.max(min, Math.min(max, n));
  }

  function formatClock(hour, minute) {
    if (hour === undefined || minute === undefined) return '--:--';
    return String(hour).padStart(2, '0') + ':' + String(minute).padStart(2, '0');
  }

  function formatVoice(value) {
    if (!value) return 'NORMAL';
    return String(value).toUpperCase();
  }

  function formatRadio(value) {
    var n = Number(value);
    if (!n || n <= 0) return 'Desligado';
    return n + ' MHz';
  }

  function formatMoney(value) {
    var n = parseInt(value, 10) || 0;
    return n.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  }
});
