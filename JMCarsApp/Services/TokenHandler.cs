using System;
using System.Collections.Generic;
using System.Text;
using System.Net.Http.Headers;

namespace JMCarsApp.Services
{
    public class TokenHandler : DelegatingHandler
    {
        private readonly SessionService _sesion;

        public TokenHandler(SessionService sesion)
        {
            _sesion = sesion;
        }

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            if(!string.IsNullOrEmpty(_sesion.Token))
            {
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _sesion.Token);

            }
            return base.SendAsync(request, cancellationToken);
        }
    }
}
