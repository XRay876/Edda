package org.edda.userservice.dto;

import org.edda.userservice.model.Interest;
import jakarta.validation.constraints.Size;

import java.util.List;

public record UpdateInterestsRequest(
        @Size(max = 7) List<Interest> interests
) {}