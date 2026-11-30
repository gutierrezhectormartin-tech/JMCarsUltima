window.chatConversacion =
{
    bajarAlFinal: function (idElemento) {
        var contenedor = document.getElementById(idElemento);
        if (!contenedor) {
            return;
        }

        contenedor.scrollTop = contenedor.scrollHeight;
    }
};
