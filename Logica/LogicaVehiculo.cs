using Logica.Interfaces;
using Modelo;
using Persistencia;
using Persistencia.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Logica
{
    public class LogicaVehiculo : ILogicaVehiculo
    {
        private readonly IPersistenciaVehiculo _persistenciaVehiculo;
        private readonly ILogicaSolicitudNotarial _logicaSolicitudNotarial;
        private readonly IPersistenciaRegistroActividad _persistenciaRegistroActividad;
        public LogicaVehiculo()
        {
            _persistenciaVehiculo = FabricaPersistencia.GetInstancia().GetPersistenciaVehiculo();
            _logicaSolicitudNotarial = FabricaLogica.GetInstancia().GetLogicaSolicitudNotarial();
            _persistenciaRegistroActividad = FabricaPersistencia.GetInstancia().GetPersistenciaRegistroActividad();
        }


       
        public List<Vehiculo> ListarVehiculos()
        {
            return _persistenciaVehiculo.ListarVehiculos();
        }

        public List<Vehiculo> ListarMisVehiculos(string idUsuario)
        {
            return _persistenciaVehiculo.ListarMisVehiculos(idUsuario);
        }

        public List<Vehiculo> BuscarGeneral(decimal pLatCli, decimal pLonCli, int pRadioKM, int? pIdMarca, decimal? pPrecioMax)
        {
            return _persistenciaVehiculo.BuscarGeneral(pLatCli, pLonCli, pRadioKM, pIdMarca, pPrecioMax);
        }

        public void Registrar(Vehiculo pVehiculo)
        {
            if (pVehiculo == null)
            {
                throw new Exception("El vehículo no puede ser nulo.");
            }
            pVehiculo.Validar();
            ValidarFotografias(pVehiculo);
            try
            {
                _persistenciaVehiculo.Registrar(pVehiculo);
            }
            catch (Exception ex)
            {
                throw new Exception(ex.Message);
            }
            try
            {
                _persistenciaRegistroActividad.RegistrarActividad(pVehiculo.Vendedor.IdUsuario, "Crea Publicacion", $"Vehiculo Id {pVehiculo.IdVehiculo} creado");
            }
            catch (Exception) // si no funca no impide publicacion
            {
            }
        }

        public List<Vehiculo> ListarPublicados()
        {
            return _persistenciaVehiculo.ListarVehiculos().Where(v => v.IdEstadoPublicacion == 2).ToList();
        }

        public PaginaResultado<Vehiculo> ListarPublicadosPaginado(int? pIdMarca, int? pIdModelo, int? pAnio, string pOrdenPrecio, int pPagina, int pTamanoPagina)
        {
            const int tamanoPorDefecto = 12;
            const int tamanoMaximo = 50;

            if(pPagina < 1)
            {
                pPagina = 1;
            }
            if(pTamanoPagina < 1)
            {
                pTamanoPagina = tamanoPorDefecto;
            }
            if(pTamanoPagina > tamanoMaximo)
            {
                pTamanoPagina = tamanoMaximo;
            }
            if(pIdMarca <= 0)
            {
                pIdMarca = null;
            }
            if(pIdModelo <= 0)
            {
                pIdModelo = null;
            }
            if(pAnio <= 0)
            {
                pAnio = null;
            }

            string orden = (pOrdenPrecio ?? "").Trim().ToLower();
            if(orden != "asc" && orden != "desc")
            {
                orden = null;
            }
            return _persistenciaVehiculo.ListarPublicadosPaginado(pIdMarca, pIdModelo, pAnio, orden, pPagina, pTamanoPagina);
        }

        public FiltrosVehiculo ListarFiltrosPublicados()
        {
            return _persistenciaVehiculo.ListarFiltrosPublicados();
        }
        public Vehiculo DetalleVehiculo(int pIdVehiculo)
        {
            return _persistenciaVehiculo.DetalleVehiculo(pIdVehiculo);
        }

        public void Modificar(Vehiculo pVehiculo, int pIdUsuario)
        {
            if (pVehiculo == null)
            {
                throw new Exception("El vehículo no puede ser nulo.");
            }

            if (pVehiculo.IdVehiculo <= 0)
            {
                throw new Exception("El vehículo a modificar no es válido.");
            }

            pVehiculo.Validar();
            ValidarFotografias(pVehiculo);

            Vehiculo vehiculoActual = _persistenciaVehiculo.DetalleVehiculo(pVehiculo.IdVehiculo);

            if(vehiculoActual == null)
            {
                throw new Exception("El vehiculo a modificar no existe");
            }
            if(vehiculoActual.Vendedor == null || vehiculoActual.Vendedor.IdUsuario != pIdUsuario)
            {
                throw new Exception("No tienes permiso para modificar este vehiculo");
            }
            if(vehiculoActual.IdEstadoPublicacion == 5 || vehiculoActual.IdEstadoPublicacion == 6)
            {
                throw new Exception("No se puede modificar un vehiculo En Tramite o Vendido");
            }
            try
            {
                _persistenciaVehiculo.Modificar(pVehiculo);
            }
            catch (Exception ex)
            {
                throw new Exception(ex.Message);
            }
            try
            {
                _persistenciaRegistroActividad.RegistrarActividad(pIdUsuario, "Modifica Vehiculo", $"Vehiculo id{pVehiculo.IdVehiculo} modificado");
            }
            catch (Exception)
            {
            }
        }

        //public void Inactivar(int pIdVehiculo)
        //{
        //    if (pIdVehiculo <= 0)
        //    {
        //        throw new Exception("El vehículo a inactivar no es válido.");
        //    }

        //    try
        //    {
        //        _persistenciaVehiculo.Inactivar(pIdVehiculo);
        //    }
        //    catch (Exception ex)
        //    {
        //        throw new Exception("Error en la lógica al inactivar el vehículo: " + ex.Message);
        //    }
        //}

        //public void Activar(int pIdVehiculo)
        //{
        //    if (pIdVehiculo <= 0)
        //    {
        //        throw new Exception("El vehículo a activar no es válido.");
        //    }

        //    try
        //    {
        //        _persistenciaVehiculo.Activar(pIdVehiculo);
        //    }
        //    catch (Exception ex)
        //    {
        //        throw new Exception("Error en la lógica al activar el vehículo: " + ex.Message);
        //    }
        //}

        public void CambiarEstado(int pIdVehiculo, int pIdEstado, int pIdRol, int pIdUsuario)
        {
            Vehiculo vehiculoActual = _persistenciaVehiculo.DetalleVehiculo(pIdVehiculo);

            if(vehiculoActual == null)
            {
                throw new Exception("El Vehiculo no existe");
            }

            ValidarPermisoCambiosEstado(vehiculoActual, pIdEstado, pIdRol, pIdUsuario);
            
            if(pIdEstado == 4 && vehiculoActual.IdEstadoPublicacion == 1)
            {
                throw new Exception("Una publicacion pendiente de aprobacion no se puede iactivar");
            }
            if(pIdEstado == 3 || pIdEstado == 4)
            {
                List<SolicituNotarial> solicitudes = _logicaSolicitudNotarial.ListarPorVehiculo(pIdVehiculo);

                if(solicitudes.Any())
                {
                    throw new Exception("El vehiculo tiene solicitudes notariales y no se puede dar de baja");
                }
            }
            _persistenciaVehiculo.CambiarEstado(pIdVehiculo, pIdEstado);
        }

        private void ValidarFotografias(Vehiculo pVehiculo)
        {
            if(pVehiculo.Fotografia == null || pVehiculo.Fotografia.Count == 0)
            {
                throw new Exception("El vehiculo debe tener al menos una fotografia");
            }
        }
        private void ValidarPermisoCambiosEstado(Vehiculo pVehiculo, int pIdEstado, int pIdRol, int pIdUsuario)
        {
            if(pIdRol == 1)
            {
                return;
            }
            if(pIdRol == 3 && pVehiculo.Vendedor != null && pVehiculo.Vendedor.IdUsuario == pIdUsuario)
            {
                bool inactivar = pIdEstado == 4 && pVehiculo.IdEstadoPublicacion == 2;
                bool reactivar = pIdEstado == 2 && pVehiculo.IdEstadoPublicacion == 4;

                if(inactivar||reactivar)
                {
                    return;
                }
            }
            throw new Exception("No tienes permiso para realizar este cambio");
        }
    }
}
    

