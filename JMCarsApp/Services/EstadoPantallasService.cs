using JMCarsApp.DTOs;

namespace JMCarsApp.Services
{
    public class EstadoPantallasService
    {
        public EstadoBusqueda Busqueda { get; private set; } = new();
        public EstadoMisVehiculos MisVehiculos { get; private set; } = new();
        public EstadoHome Home { get; private set; } = new();
        public EstadoSolicitudesEscribano SolicitudesEscribano { get; private set; } = new();

        public void Limpiar()
        {
            Busqueda = new();
            MisVehiculos = new();
            Home = new();
            SolicitudesEscribano = new();
        }
    }

    public class EstadoSolicitudesEscribano
    {
        public int? Estado { get; set; }
        public string Buscar { get; set; } = "";
        public int CantidadVisible { get; set; } = 10;
    }

    public class EstadoBusqueda
    {
        public double? Latitud { get; set; }
        public double? Longitud { get; set; }
        public int RadioKM { get; set; } = 5;
        public bool Consultado { get; set; }
        public List<VehiculoDTO> Resultados { get; set; } = new();
    }

    public class EstadoMisVehiculos
    {
        public int? Estado { get; set; }
        public string Buscar { get; set; } = "";
        public int CantidadVisible { get; set; } = 10;
    }

    public class EstadoHome
    {
        public int? IdMarca { get; set; }
        public int? IdModelo { get; set; }
        public int? Anio { get; set; }
        public string? OrdenPrecio { get; set; }
        public int Pagina { get; set; } = 1;
    }
}
