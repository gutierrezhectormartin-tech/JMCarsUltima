using System;
using System.Collections.Generic;
using System.Text;

namespace JMCarsApp.DTOs
{
    public class LoginRespuestaDTO
    {
        public UsuarioDTO Usuario { get; set; }
        public string Token { get; set; }
    }
}
