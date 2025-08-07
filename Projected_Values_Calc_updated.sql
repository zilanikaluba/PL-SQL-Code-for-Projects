  ----Compute the Projected Values
        --Compute New Average earnings
        Next_NAE_1 := 6109 * GROWTH_FACTOR;

        Next_NAE_2 := Next_NAE_1 * GROWTH_FACTOR;

        Next_NAE_3 := Next_NAE_2 * GROWTH_FACTOR;

        Next_NAE_4 := Next_NAE_3 * GROWTH_FACTOR;

        Next_NAE_5 := Next_NAE_4 * GROWTH_FACTOR;

        --Compute New Salaries
        salary1 := salary * GROWTH_FACTOR;

        salary2 := salary1 * GROWTH_FACTOR;

        salary3 := salary2 * GROWTH_FACTOR;

        salary4 := salary3 * GROWTH_FACTOR;

        salary5 := salary4 * GROWTH_FACTOR;


        --Compute total contribution for the year1 to Year 5
        IF Salary1 >= (Next_NAE_1 * 4)
        THEN
            Total_Contribution_for_Year1 := (Next_NAE_1 * 0.2) * 12;
        ELSE
            Total_Contribution_for_Year1 := (Salary1 * 0.1) * 12;
        END IF;

        IF Salary2 >= (Next_NAE_2 * 4)
        THEN
            Total_Contribution_for_Year2 := (Next_NAE_2 * 0.2) * 12;
        ELSE
            Total_Contribution_for_Year2 := (Salary2 * 0.1) * 12;
        END IF;


        IF Salary3 >= (Next_NAE_3 * 4)
        THEN
            Total_Contribution_for_Year3 := (Next_NAE_3 * 0.2) * 12;
        ELSE
            Total_Contribution_for_Year3 := (Salary3 * 0.1) * 12;
        END IF;

        IF Salary4 >= (Next_NAE_4 * 4)
        THEN
            Total_Contribution_for_Year4 := (Next_NAE_4 * 0.2) * 12;
        ELSE
            Total_Contribution_for_Year4 := (Salary4 * 0.1) * 12;
        END IF;

        IF Salary5 >= (Next_NAE_5 * 4)
        THEN
            Total_Contribution_for_Year5 := (Next_NAE_5 * 0.2) * 12;
        ELSE
            Total_Contribution_for_Year5 := (Salary5 * 0.1) * 12;
        END IF;

        --Compute total indexed Amount for Year 1 to Year 5
        Year1_Indexed_Amount :=
            v_index_amt * GROWTH_FACTOR + Total_Contribution_for_Year1;

        Year2_Indexed_Amount :=
              Year1_Indexed_Amount * GROWTH_FACTOR
            + Total_Contribution_for_Year2;

        Year3_Indexed_Amount :=
              Year2_Indexed_Amount * GROWTH_FACTOR
            + Total_Contribution_for_Year3;

        Year4_Indexed_Amount :=
              Year3_Indexed_Amount * GROWTH_FACTOR
            + Total_Contribution_for_Year4;

        Year5_Indexed_Amount :=
              Year4_Indexed_Amount * GROWTH_FACTOR
            + Total_Contribution_for_Year5;