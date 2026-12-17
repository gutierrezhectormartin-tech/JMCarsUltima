using Logica;
using Logica.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Modelo;
using WebAPI.Services;


namespace WebAPI.Controllers
{
    

    [Route("api/[controller]")]
    [ApiController]
    public class VehiculoController : ControllerBase
    {
        private readonly ILogicaVehiculo _logicaVehiculo;
        private readonly IEmailService _emailService;
        public VehiculoController(IEmailService emailService)
        {
         
            _logicaVehiculo = FabricaLogica.GetInstancia().GetLogicaVehiculo();
            _emailService = emailService;
        }

        [Authorize(Roles = "Administrador")]
        [HttpGet("listar")]
        public IActionResult ListarVehiculos()
        {
            try
            {
                List<Vehiculo> vehiculos = _logicaVehiculo.ListarVehiculos();
                if(vehiculos == null || !vehiculos.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado vehiculos a listar" });
                }
                return Ok(vehiculos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpGet("listar-publicados")]
        public IActionResult ListarPublicados()
        {
            try
            {
                List<Vehiculo> vehiculos = _logicaVehiculo.ListarPublicados();
                if (vehiculos == null || !vehiculos.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado vehiculos publicados" });
                }
                return Ok(vehiculos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpGet("publicados")]
        public IActionResult ListarPublicadosPaginado(int? idMarca = null, int? idModelo = null, int? anio = null, string ordenPrecio = null, int pagina = 1, int tamanoPagina = 12)
        {
            try
            {
                PaginaResultado<Vehiculo> resultado = _logicaVehiculo.ListarPublicadosPaginado(idMarca, idModelo, anio, ordenPrecio, pagina, tamanoPagina);
                return Ok(resultado);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpGet("filtros")]
        public IActionResult ListarFiltrosPublicados()
        {
            try
            {
                FiltrosVehiculo filtros = _logicaVehiculo.ListarFiltrosPublicados();
                return Ok(filtros);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("mis-vehiculos/{idUsuario}")]
        public IActionResult ListarMisVehiculos(string idUsuario)
        {
            if(!User.EsAdministrador() && User.ObtenerIdUsuario().ToString() != idUsuario)
            {
                return Forbid();
            }
            try
            {
                if (string.IsNullOrEmpty(idUsuario))
                {
                    return BadRequest(new { mensaje = "El ID de usuario es requerido." });
                }

                List<Vehiculo> misVehiculos = _logicaVehiculo.ListarMisVehiculos(idUsuario);

                if (misVehiculos == null || !misVehiculos.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado vehículos para este usuario" });
                }

                return Ok(misVehiculos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpGet("detalle/{id}")]
        public IActionResult DetalleVehiculo(int id)
        {
            try
            {
                if (id <= 0)
                {
                    return BadRequest(new { mensaje = "El ID del vehículo debe ser un número válido." });
                }

                Vehiculo vehiculo = _logicaVehiculo.DetalleVehiculo(id);

                if (vehiculo == null)
                {
                    return NotFound(new { mensaje = "No se encontró el vehículo solicitado." });
                }

                bool estadoOculto = vehiculo.IdEstadoPublicacion == 1 || vehiculo.IdEstadoPublicacion == 3 || vehiculo.IdEstadoPublicacion == 4;

                if(estadoOculto)
                {
                    bool autenticado = User.Identity?.IsAuthenticated == true;
                    bool esAdministradorODueno = autenticado && (User.EsAdministrador() || (vehiculo.Vendedor != null && vehiculo.Vendedor.IdUsuario == User.ObtenerIdUsuario()));

                    if(!esAdministradorODueno)
                    {
                        return NotFound(new { mensaje = "No se encontró el vehiculo" }); // No queremos dar info si el vehiculo existe o no
                    }
                }
                bool puedeVerDatosPrivados = User.Identity?.IsAuthenticated == true && (User.EsAdministrador() || (vehiculo.Vendedor != null && vehiculo.Vendedor.IdUsuario == User.ObtenerIdUsuario()));
                if(!puedeVerDatosPrivados && vehiculo.Vendedor != null)
                {
                    vehiculo.Vendedor.Cedula = "";
                    vehiculo.Vendedor.Telefono = "";
                    vehiculo.Vendedor.Email = "";
                }
                return Ok(vehiculo);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Cliente")]
        [HttpPost("registrar")]
        public IActionResult RegistrarVehiculo([FromBody] Vehiculo pVehiculo)
        {
            try
            {
                if (pVehiculo == null)
                {
                    return BadRequest(new { mensaje = "Los datos del vehículo no son válidos o vienen vacíos." });
                }
                if(pVehiculo.Vendedor == null || pVehiculo.Vendedor.IdUsuario != User.ObtenerIdUsuario())
                {
                    return Forbid();
                }
                _logicaVehiculo.Registrar(pVehiculo);

                return Ok(new { mensaje = "Vehículo registrado con éxito" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Cliente")]
        [HttpPut("modificar")]
        public IActionResult ModificarVehiculo([FromBody] Vehiculo pVehiculo)
        {
            try
            {
                if (pVehiculo == null)
                {
                    return BadRequest(new { mensaje = "Los datos del vehículo no son válidos o vienen vacíos." });
                }

                _logicaVehiculo.Modificar(pVehiculo, User.ObtenerIdUsuario());

                return Ok(new { mensaje = "Vehículo modificado con éxito" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message });
            }
        }

        //[HttpPut("inactivar/{id}")]
        //public IActionResult InactivarVehiculo(int id)
        //{
        //    try
        //    {
        //        if (id <= 0)
        //        {
        //            return BadRequest(new { mensaje = "El ID del vehículo debe ser un número válido." });
        //        }

        //        _logicaVehiculo.Inactivar(id);

        //        return Ok(new { mensaje = "Vehículo inactivado con éxito" });
        //    }
        //    catch (Exception ex)
        //    {
        //        return BadRequest(new { error = ex.Message });
        //    }
        //}

        //[HttpPut("activar/{id}")]
        //public IActionResult ActivarVehiculo(int id)
        //{
        //    try
        //    {
        //        if (id <= 0)
        //        {
        //            return BadRequest(new { mensaje = "El ID del vehículo debe ser un número válido." });
        //        }

        //        _logicaVehiculo.Activar(id);

        //        return Ok(new { mensaje = "Vehículo activado con éxito" });
        //    }
        //    catch (Exception ex)
        //    {
        //        return BadRequest(new { error = ex.Message });
        //    }
        //}

        [AllowAnonymous]
        [HttpGet("buscar")]
        public IActionResult BuscarGeneral(decimal latCli, decimal lonCli, int radioKM, int? idMarca = null, decimal? precioMax = null)
        {
            try
            {
                List<Vehiculo> vehiculos = _logicaVehiculo.BuscarGeneral(latCli, lonCli, radioKM, idMarca, precioMax);

                if(vehiculos == null || !vehiculos.Any())
                {
                    return NotFound(new { mensaje = "No se encontraron vehiculos con las condiciones de busqueda ingresadas" });
                }

                return Ok(vehiculos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpPut("estado/{id}")]
        public async Task<IActionResult> CambiarEstado(int id, [FromBody] CambiarEstadoRequest request)
        {
            try
            {
                _logicaVehiculo.CambiarEstado(id, request.IdEstado, User.ObtenerIdRol(), User.ObtenerIdUsuario());
                

                if((request.IdEstado == 2 || request.IdEstado == 3) && User.ObtenerIdRol() != 3)
                {
                    try
                    {
                        Vehiculo vehiculo = _logicaVehiculo.DetalleVehiculo(id);

                        if (vehiculo?.Vendedor?.Email != null)
                        {
                            string estado = request.IdEstado == 2 ? "Aprobada" : "Rechazada";
                            string asunto = $"Tu publicacion en JMCars ha sido {estado}";
                            string cuerpo = $"Hola {vehiculo.Vendedor.NombreCompleto}, tu publicacion de {vehiculo.Modelo.Marca.NombreMarca} {vehiculo.Modelo.Modelo} {vehiculo.Anio}  en JMCars ha sido {estado}.";

                            await _emailService.EnviarCorreo(vehiculo.Vendedor.Email, vehiculo.Vendedor.NombreCompleto, asunto, cuerpo);


                        }
                    }
                    catch (Exception)
                    {

                    }
                }

                return Ok(new { mensaje = "Estado actualizado correctamente." });
            }
            catch (Exception ex)
            {
                return BadRequest( new { error = ex.Message });
            }
        }
    }
    public class CambiarEstadoRequest
    {
        public int IdEstado { get; set; }
        public int IdRol { get; set; }
    }
}
