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
    public class EscribanoController : ControllerBase
    {
        private readonly ILogicaEscribano _logicaEscribano;

        public EscribanoController()
        {
            _logicaEscribano = FabricaLogica.GetInstancia().GetLogicaEscribano();
        }

        [AllowAnonymous]
        [HttpPost("registrar")]
        public IActionResult Registrar([FromBody] RegistroEscribanoRequest escribano)
        {
            if (!escribano.AceptaTerminos)
            {
                return BadRequest(new { mensaje = "Debe aceptar los terminos y condiciones para registrarse" });
            }
            if (string.IsNullOrEmpty(escribano.Escribano.Contrasena))
            {
                return BadRequest(new { mensaje = "La contraseña es obligatoria." });
            }

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            try
            {
                escribano.Escribano.FechaAceptacionTerminos = DateTime.Now;
                _logicaEscribano.Registrar(escribano.Escribano);
                return Ok(new { mensaje = "Escribano resgitrado con éxito" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("activos")]
        public IActionResult ListarActivos()
        {
            try
            {
                List<Escribano> escribanos = _logicaEscribano.ListarActivos();

                if (escribanos == null || !escribanos.Any())
                {
                    return NotFound(new { mensaje = "No se han encontrado escribanos activos" });
                }

                return Ok(escribanos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Administrador")]
        [HttpGet("todos")]
        public IActionResult ListarTodos()
        {
            try
            {
                List<Escribano> escribanos = _logicaEscribano.ListarTodos();

                if (escribanos == null || !escribanos.Any())
                {
                    return NotFound(new { mensaje = "No hay escribanos registrados" });
                }

                return Ok(escribanos);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("{id}")]
        public IActionResult ObtenerPorId(int id)
        {
            if (!User.EsAdministrador() && User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            try
            {
                Escribano escribano = _logicaEscribano.ObtenerPorId(id);
                if (escribano == null)
                {
                    return NotFound(new { mensaje = "Escribano no encontrado" });
                }
                return Ok(escribano);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpPut("{id}")]
        public IActionResult ActualizarPerfil(int id, [FromBody] Escribano escribano)
        {
            if (User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                escribano.IdUsuario = id;
                _logicaEscribano.ActualizarPerfil(escribano);

                return Ok(new { mensaje = "Perfil actualizado correctamente" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpDelete("{id}/inactivar")]
        public IActionResult Inactivar(int id)
        {
            if (!User.EsAdministrador() && User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            try
            {
                _logicaEscribano.Inactivar(id);
                return Ok(new { mensaje = "La cuenta ha sido correctametne inactivada" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id}/activar")]
        public IActionResult Activar(int id)
        {
            try
            {
                _logicaEscribano.Activar(id);
                return Ok(new { mensaje = "La cuenta del escribano ha sido activada" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id}/aprobar")]
        public IActionResult Aprobar(int id)
        {
            try
            {
                _logicaEscribano.Aprobar(id);
                return Ok(new { mensaje = "La cuenta del escribano fue aprobada" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id}/rechazar")]
        public IActionResult Rechazar(int id)
        {
            try
            {
                _logicaEscribano.Rechazar(id);
                return Ok(new { mensaje = "La cuenta del escribano ha sido rechazada" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

    }

    public class RegistroEscribanoRequest
    {
        public Escribano Escribano { get; set; }
        public bool AceptaTerminos { get; set; }
    }
}
