package org.edda.articleservice.dto;


import java.util.List;

public record PageResponse<T>(List<T> items, long total) {}