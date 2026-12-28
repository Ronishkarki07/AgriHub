package org.bic.agrihub.Controller;

import org.springframework.core.io.ClassPathResource;
import org.springframework.http.MediaType;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.util.HtmlUtils;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

@RestController
public class AdminLoginController {
    @GetMapping(value = "/login", produces = MediaType.TEXT_HTML_VALUE)
    public String login(CsrfToken token) throws IOException {
        var template = new ClassPathResource("templates/login.html");
        return template.getContentAsString(StandardCharsets.UTF_8)
                .replace("{{csrf}}", HtmlUtils.htmlEscape(token.getToken()));
    }
}
