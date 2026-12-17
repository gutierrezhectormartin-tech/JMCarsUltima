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
    public class SolicitudNotarialController : ControllerBase
    {
        private readonly ILogicaSolicitudNotarial _logicaSolicitud;

        public SolicitudNotarialController()
        {
            _logicaSolicitud = FabricaLogica.GetInstancia().GetLogicaSolicitudNotarial();
        }

        [Authorize(Roles = "Cliente")]
        [HttpPost("crear")]
        public IActionResult Crear([FromBody] SolicitudNotarialRequest solicitud)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            if (solicitud.IdVehiculo <= 0 || solicitud.IdEscribano <= 0)
            {
                return BadRequest(new { mensaje = "Debe indicar el cliente, el vehículo y el escribano." });
            }

            try
            {
                _logicaSolicitud.Crear(User.ObtenerIdUsuario(), solicitud.IdVehiculo, solicitud.IdEscribano);
                return Ok(new { mensaje = "Solicitud enviada con éxito" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { mensaje = ex.Message });
            }
        }

        [Authorize(Roles = "Escribano")]
        [HttpPut("{id}/aceptar")]
        public IActionResult Aceptar(int id)
        {
            try
            {
                _logicaSolicitud.Aceptar(id, User.ObtenerIdUsuario());
                return Ok(new { mensaje = "Solicitud aceptada correctamente" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { mensaje = ex.Message });
            }
        }

        [Authorize(Roles = "Escribano")]
        [HttpPut("{id}/rechazar")]
        public IActionResult Rechazar(int id)
        {
            try
            {
                _logicaSolicitud.Rechazar(id, User.ObtenerIdUsuario());
                return Ok(new { mensaje = "Solicitud rechazada correctamente" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { mensaje = ex.Message });
            }
        }

        
        [HttpGet("{id}")]
        public IActionResult ObtenerPorId(int id)
        {
            try
            {
                SolicitudEscribano solicitud = _logicaSolicitud.ObtenerPorId(id);

                if (solicitud == null)
                {
                    return NotFound(new { mensaje = "Solicitud no encontrada" });
                }

                bool esParticipante = User.EsAdministrador()
                    || solicitud.Escribano.IdUsuario == User.ObtenerIdUsuario()
                    || solicitud.Solicitud.Cliente.IdUsuario == User.ObtenerIdUsuario();

                if(!esParticipante)
                {
                    return NotFound(new { mensaje = "Solicitud no encontrada" });
                }
                return Ok(solicitud);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("por-cliente/{idCliente}")]
        public IActionResult ListarPorCliente(int idCliente)
        {
            if(!User.EsAdministrador() && User.ObtenerIdUsuario() != idCliente)
            {
                return Forbid();
            }
            try
            {
                List<SolicitudEscribano> solicitudes = _logicaSolicitud.ListarPorCliente(idCliente);

                if (solicitudes == null || !solicitudes.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado solicitudes para este cliente" });
                }

                return Ok(solicitudes);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("por-escribano/{idEscribano}")]
        public IActionResult ListarPorEscribano(int idEscribano)
        {
            if(!User.EsAdministrador() && User.ObtenerIdUsuario() != idEscribano)
            {
                return Forbid();
            }
            try
            {
                List<SolicitudEscribano> solicitudes = _logicaSolicitud.ListarPorEscribano(idEscribano);

                if (solicitudes == null || !solicitudes.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado solicitudes para este escribano" });
                }

                return Ok(solicitudes);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("compraventa/por-escribano/{idEscribano}")]
        public IActionResult ListarComprasVentaPorEscribano(int idEscribano)
        {
            if (!User.EsAdministrador() && User.ObtenerIdUsuario() != idEscribano)
            {
                return Forbid();
            }

            try
            {
                List<CompraVenta> compras = _logicaSolicitud.ListarComprasVentaPorEscribano(idEscribano);
                if(compras == null || !compras.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado CompraVentas para este escribano" });
                }
                return Ok(compras);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Escribano")]
        [HttpPut("compraventa/{idCompraVenta}/estado")]
        public IActionResult CambiarEstadoCompraVenta(int idCompraVenta, [FromBody] CambiarEstadoCompraVentaRequest request)
        {
            try
            {
                _logicaSolicitud.CambiarEstadoCompraVenta(idCompraVenta, request.IdEstadoCompraVenta, User.ObtenerIdUsuario());
                return Ok(new { mensaje = "Estado de Compraventa modificado correctamente" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { mensaje = ex.Message });
            }
        } 
    }

    public class SolicitudNotarialRequest
    {
        public int IdVehiculo { get; set; }
        public int IdEscribano { get; set; }
    }

    public class CambiarEstadoCompraVentaRequest
    {
        public int IdEstadoCompraVenta { get; set; }
    }
}
