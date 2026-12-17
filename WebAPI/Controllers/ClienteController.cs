using Logica;
using Logica.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using Modelo;
using WebAPI.Services;

namespace WebAPI.Controllers
{
    public class ActualizarPerfilClienteRequest
    {
        public string NombreCompleto { get; set; }
        public string Telefono { get; set; }
    }

    public class RegistroClienteRequest
    {
        public Cliente Cliente { get; set; }
        public bool AceptaTerminos { get; set; }
    }

    [Route("api/[controller]")]
    [ApiController]
    public class ClienteController : ControllerBase
    {
        private readonly ILogicaCliente _logicaCliente;

        public ClienteController()
        {
            _logicaCliente = FabricaLogica.GetInstancia().GetLogicaCliente();
        }


        [AllowAnonymous]
        [HttpPost("registrar")]
        public IActionResult Registrar([FromBody] RegistroClienteRequest cliente)
        {
            if(!cliente.AceptaTerminos)
            {
                return BadRequest(new { mensaje = "Debe aceptar los terminos y condiciones para registrarse" });
            }

            if (string.IsNullOrEmpty(cliente.Cliente.Contrasena))
            {
                return BadRequest(new { mensaje = "La contraseña es obligatoria." });
            }

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            try
            {
                cliente.Cliente.FechaAceptacionTerminos = DateTime.Now;
                _logicaCliente.Registrar(cliente.Cliente);
                return Ok(new { mensaje = "Registro realizado con éxito." });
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
                List<Cliente> clientes = _logicaCliente.ListarTodos();

                if (clientes == null || !clientes.Any())
                {
                    return NotFound(new { mensaje = "No hay clientes registrados" });
                }

                return Ok(clientes);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpGet("{id}")]
        public IActionResult ObtenerPorId(int id)
        {
            if(!User.EsAdministrador() && User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            try
            {
                Cliente cliente = _logicaCliente.ObtenerPorId(id);
                if (cliente == null)
                {
                    return NotFound(new { mensaje = "Cliente no encontrado" });
                }

                return Ok(cliente);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpPut("{id}")]
        public IActionResult ActualizarPerfil(int id, [FromBody] Cliente cliente)
        {
            if(User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);                
            }
            try
            {
                cliente.IdUsuario = id;
                _logicaCliente.ActualizarPerfil(cliente);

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
            if(!User.EsAdministrador() && User.ObtenerIdUsuario() != id)
            {
                return Forbid();
            }
            try
            {
                _logicaCliente.Inactivar(id);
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
                _logicaCliente.Activar(id);
                return Ok(new { mensaje = "La cuenta del cliente ha sido activada" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

    }
}

