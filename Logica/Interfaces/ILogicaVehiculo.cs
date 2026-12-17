using Modelo;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Logica.Interfaces
{
    public interface ILogicaVehiculo
    {
        List<Vehiculo> ListarVehiculos();
        List<Vehiculo> ListarPublicados();
        PaginaResultado<Vehiculo> ListarPublicadosPaginado(int? pIdMarca, int? pIdModelo, int? pAnio, string pOrdenPrecio,int pPagina, int pTamanoPagina);
        FiltrosVehiculo ListarFiltrosPublicados();
        List<Vehiculo> ListarMisVehiculos(string idUsuario);

        Vehiculo DetalleVehiculo(int pIdVehiculo);

        List<Vehiculo> BuscarGeneral(decimal pLatCli, decimal pLonCli, int pRadioKm, int? pIdMarca, decimal? pPrecioMax);

        void Registrar(Vehiculo pVehiculo);

        void Modificar(Vehiculo pVehiculo, int pIdUsuario);

        //void Inactivar(int pIdVehiculo);

        //void Activar(int pIdVehiculo);
        void CambiarEstado(int pIdVehiculo, int pIdEstado, int pIdRol, int pIdUsuario);
    }
}
