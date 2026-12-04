package com.itwizard.javawebapp.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HomeController {

    @GetMapping("/")
    public String home() {
        return "Welcome to IT Wizard Java Web Application!";
    }

    @GetMapping("/about")
    public String about() {
        return "This application is developed for DevOps CI/CD practice.";
    }

    @GetMapping("/api/health")
    public String health() {
        return "Application is running successfully!";
    }
}