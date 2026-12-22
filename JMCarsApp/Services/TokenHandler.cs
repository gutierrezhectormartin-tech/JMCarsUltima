using System;
using System.Collections.Generic;
using System.Text;
using System.Net.Http.Headers;
using System.Net;

namespace JMCarsApp.Services
{
    public class TokenHandler : DelegatingHandler
    {
        private readonly SessionService _sesion;

        public TokenHandler(SessionService sesion)
        {
            _sesion = sesion;
        }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            string? token = _sesion.Token;

            if(!string.IsNullOrEmpty(token))
            {
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);

            }

            HttpResponseMessage respuesta = await base.SendAsync(request, cancellationToken);

            bool esLogin = request.RequestUri != null && request.RequestUri.AbsolutePath.EndsWith("api/Usuario/login", StringComparison.OrdinalIgnoreCase);
            
            if(!string.IsNullOrEmpty(token) && respuesta.StatusCode == HttpStatusCode.Unauthorized && !esLogin && _sesion.Token == token )
            {
                _sesion.Vencer();
            }

            return respuesta;
        }
    }
}
