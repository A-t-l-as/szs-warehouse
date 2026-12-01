package com.szs.warehouse;

import java.net.NetworkInterface;

import org.springframework.boot.web.server.context.WebServerInitializedEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@Configuration 
class InnerApplication implements ApplicationListener<WebServerInitializedEvent> {
    static int port;

    @Override
    public void onApplicationEvent(WebServerInitializedEvent event) {
        InnerApplication.port = event.getWebServer().getPort();
    }
}

@RestController
public class HelloController {

  @GetMapping("/")
  public String index() {
    return "Welcome from spring boot framework!, listening on port: " + Integer.toString(InnerApplication.port);
  }

}
