window.mapaDetalle =
{
    mapa: null,

    mostrar: function (idElemento, lat, lon, titulo) {
        var contenedor = document.getElementById(idElemento);
        if (!contenedor) {
            return;
        }

        if (this.mapa) {
            this.mapa.remove();
            this.mapa = null;
        }

        this.mapa = L.map(idElemento).setView([lat, lon], 15);

        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; OpenStreetMap contributors'
        }).addTo(this.mapa);

        L.marker([lat, lon]).addTo(this.mapa).bindPopup(titulo).openPopup();
    }
};
window.mapaBusqueda =
{
    mapa: null,
    circulo: null,
    marcadores: [],

    mostrar: function (idElemento, lat, lon, radioKM) {
        var contenedor = document.getElementById(idElemento);
        if (!contenedor) {
            return;
        }

        if (this.mapa) {
            this.mapa.remove();
            this.mapa = null;
            this.marcadores = [];
        }

        var iconoRojo = new L.Icon({
            iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-red.png',
            shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
            iconSize: [25, 41],
            iconAnchor: [12, 41]
        });

        this.mapa = L.map(idElemento).setView([lat, lon], 13);

        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; OpenStreetMap contributors'
        }).addTo(this.mapa);

        L.marker([lat, lon], { icon: iconoRojo }).addTo(this.mapa).bindPopup('Tu ubicacion');

        this.circulo = L.circle([lat, lon], { radius: radioKM * 1000, color: 'blue', fillOpacity: 0.1 }).addTo(this.mapa);
        this.mapa.fitBounds(this.circulo.getBounds());
    },
    escapar: function (texto) {
        var div = document.createElement('div');
        div.textContent = texto;
        return div.innerHTML;
    },
    agregarVehiculos: function (vehiculos) {
        if (!this.mapa) {
            return;
        }
        this.marcadores.forEach(function (m) {
            m.remove();
        });
        this.marcadores = [];

        var self = this;
        vehiculos.forEach(function (v) {
            var marcador = L.marker([v.lat, v.lon]).addTo(self.mapa);
            marcador.bindPopup(
                '<b>' + self.escapar(v.marca) + ' ' + self.escapar(v.modelo) + '</b><br>' +
                'Año: ' + v.anio + '<br>' +
                'Precio: U$S ' + v.precio.toLocaleString('es-UY') + '<br>' +
                'Km: ' + v.km.toLocaleString('es-UY') + '<br><br>' +
                '<a href="vehiculo/' + v.id + '?origen=buscar">Ver vehiculo</a>');
            self.marcadores.push(marcador);
        });
    }
};